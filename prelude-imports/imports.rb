#!/usr/bin/env ruby
# frozen_string_literal: true

# Replace the implicit Prelude import of every module under a directory by
# a listed import of the Prelude names it uses, from their public homes.
#
#   imports.rb preamble
#       Print the preamble: one listed import per home module, Prelude
#       last, built from homes.txt.
#   imports.rb analyze [--skip FILE] [--json FILE] DIR...
#       Classify every source: to insert into, to skip (an explicit
#       Prelude import, NoImplicitPrelude or RebindableSyntax in a pragma or
#       the package's default-extensions, a preprocessor-generated file),
#       or to leave for hand work (an explicit-brace layout, code on the
#       header's line, a header-less file that includes another Haskell
#       file, a fragment another file includes).
#   imports.rb insert [--skip FILE] [--json FILE] DIR...
#       The same, and splice the preamble into the files to insert into.
#   imports.rb collect --layout hadrian|testsuite|cabal --dumps DIR...
#       [--missing keep|bare] [--json FILE] DIR...
#       After a build with -ddump-minimal-imports, replace each preamble by
#       the import lines the dumps justify (none when the module uses no
#       Prelude name). A module without a dump keeps its preamble (keep),
#       gets a bare `import Prelude` with a marker comment (bare), or is
#       put back as it was (revert: the build never compiled it).
#   imports.rb revert DIR...
#       Remove the preamble again.
#   imports.rb report JSON...
#       Aggregate the JSON files of insert and collect runs.
#
# Paths in the output are relative to the repository root, the parent of
# this directory. Lines are filled to 76 columns.

require 'optparse'
require 'json'
require 'set'
require_relative 'lib/homes'
require_relative 'lib/format'
require_relative 'lib/source'
require_relative 'lib/cabal'
require_relative 'lib/collect'

module PreludeImports
  ROOT = File.expand_path('..', __dir__)
  SKIP_DIRS = %w[dist dist-newstyle .git .stack-work _build _build-lateccs _build-verify].freeze
  MARKER = '-- prelude-imports: no dump; list the names by hand'
  # Added to the preamble of a module that refers to Prelude names
  # qualified, which the implicit import allowed.
  QUALIFIED_LINE = 'import qualified Prelude'

  def self.rel(path)
    File.expand_path(path).delete_prefix(ROOT + '/')
  end

  # Every Haskell source under the directories, sorted.
  def self.sources(dirs)
    files = []
    dirs.each do |d|
      if File.file?(d)
        files << d
        next
      end
      Dir.glob(File.join(d, '**', '*'), File::FNM_DOTMATCH).each do |f|
        next unless File.file?(f) && !File.symlink?(f)
        next unless Source.kind_of(f)
        next if f.split('/').any? { |c| SKIP_DIRS.include?(c) }

        files << f
      end
    end
    files.uniq.sort
  end

  # Skip patterns: one path or glob per line, relative to the root.
  def self.load_skip(file)
    return [] unless file && File.exist?(file)

    File.readlines(file).map(&:strip).reject { |l| l.empty? || l.start_with?('#') }
  end

  def self.skipped_by_list?(path, patterns)
    r = rel(path)
    # Plain paths are looked up as a set (a skip list may hold thousands);
    # a pattern ending in `/*` covers everything below that directory.
    @skip_exact = nil unless @skip_patterns.equal?(patterns)
    @skip_patterns = patterns
    @skip_exact ||= patterns.reject { |p| p.match?(/[*?\[]/) }.to_set
    return true if @skip_exact.include?(r)

    patterns.any? { |p| p.match?(/[*?\[]/) && (File.fnmatch?(p, r, File::FNM_PATHNAME) || (p.end_with?("/*") && r.start_with?(p.chomp("*")))) }
  end

  # Files that other files `#include` (a fragment of a module, which gets
  # its imports from the module around it), found by scanning every file
  # under the directories for quoted include lines.
  class IncludeIndex
    INCLUDE = /^[ \t]*#[ \t]*include[ \t]+"([^"]+)"/

    def initialize(dirs)
      @included = Set.new
      dirs.each do |d|
        Dir.glob(File.join(d, '**', '*.{hs,hsc,lhs,h,x,y,hs-boot}')).each do |f|
          next if f.split('/').any? { |c| SKIP_DIRS.include?(c) }

          File.binread(f).scan(INCLUDE) { |(inc)| @included << File.expand_path(inc, File.dirname(f)) }
        end
      end
    end

    def included?(path)
      @included.include?(File.expand_path(path))
    end

    # Whether a file includes another that carries Haskell (a header or
    # imports), so that its own imports must not come from this file.
    # Whether a file it includes carries a Prelude import of its own.
    def self.includes_prelude_import?(src)
      src.code.scan(INCLUDE).any? do |(inc)|
        f = File.expand_path(inc, File.dirname(src.path))
        File.file?(f) && File.binread(f).match?(/^[ \t]*import[ \t]+(qualified[ \t]+)?Prelude(?![\w.])/)
      end
    end

    def self.includes_haskell?(src)
      src.code.scan(INCLUDE).any? do |(inc)|
        f = File.expand_path(inc, File.dirname(src.path))
        inc.end_with?('.hs', '.lhs') || (File.file?(f) && File.binread(f).match?(/^[ \t]*(module|import)[ \t]/))
      end
    end
  end

  # The package-level extensions of the nearest .cabal, cached per directory.
  class PackageIndex
    def initialize(roots)
      @roots = roots.map { |r| File.expand_path(r) }
      @cache = {}
    end

    def cabal_for(path)
      dir = File.dirname(File.expand_path(path))
      return @cache[dir] if @cache.key?(dir)

      # The search is bounded by the repository root, not by the directory
      # given, since a project's wrapper packages are entered through their
      # source directories (symbolic links the glob does not follow).
      f = Cabal.nearest(dir, ROOT)
      @cache[dir] = f && (@cabals ||= {})[f] ||= Cabal.new(f)
    end

    # A source under a test directory the testsuite drives (one with an
    # all.T on the way up to the package) is compiled on its own, without
    # the package's default extensions.
    def testsuite_driven?(path, cabal_dir)
      dir = File.dirname(File.expand_path(path))
      while dir.start_with?(cabal_dir) && dir != cabal_dir
        return true if File.exist?(File.join(dir, 'all.T'))

        dir = File.dirname(dir)
      end
      false
    end

    def package_skip(path)
      c = cabal_for(path)
      return nil unless c
      return nil if testsuite_driven?(path, File.expand_path(c.dir))

      exts = c.default_extensions
      return :no_implicit_prelude if exts.include?('NoImplicitPrelude')
      return :rebindable_syntax if exts.include?('RebindableSyntax')

      nil
    end
  end

  # One file's classification for insert.
  def self.classify(path, skip_patterns, packages, preamble = nil, includes = nil)
    r = { 'path' => rel(path) }
    if skipped_by_list?(path, skip_patterns)
      return r.merge('status' => 'skipped', 'reason' => 'skip-list')
    end
    if (ps = packages.package_skip(path))
      return r.merge('status' => 'skipped', 'reason' => "package-#{ps.to_s.tr('_', '-')}")
    end

    src = Source.new(path)
    r['module'] = src.module_name
    r['kind'] = src.kind.to_s + (src.style ? "-#{src.style}" : '')
    return r.merge('status' => 'already') if preamble && src.find_block(preamble)

    # A file that includes another file carrying a header or imports takes
    # them from it, and a file another one includes is a fragment of that
    # module: neither gets a preamble of its own.
    # An included file with a module header is a template (bytestring's
    # ReadInt, filepath's and os-string's Common): it is the module, and
    # gets the preamble, while the file including it holds only defines.
    # An included file without a header is a fragment of the module around
    # it.
    if includes&.included?(path)
      return r.merge('status' => 'hand', 'reason' => 'included-fragment') unless src.header&.where_pos

      r['template'] = true
    end
    # A file that includes another Haskell file and has a header of its own
    # takes the preamble after that header: the included code, header-less,
    # is the rest of the module. One without a header is defines only.
    if IncludeIndex.includes_haskell?(src)
      return r.merge('status' => 'hand', 'reason' => 'includes-haskell-file') unless src.header&.where_pos
      # The included code may import the Prelude itself (vault's Spec.h):
      # then the including module has its import.
      return r.merge('status' => 'skipped', 'reason' => 'included-prelude-import') if IncludeIndex.includes_prelude_import?(src)

      r['flags'] = ['includes-haskell-file']
    end

    flags = src.pragma_flags
    return r.merge('status' => 'skipped', 'reason' => 'preprocessed') if flags.include?(:preprocessed)
    return r.merge('status' => 'skipped', 'reason' => 'pragma-no-implicit-prelude') if flags.include?(:no_implicit_prelude)
    return r.merge('status' => 'skipped', 'reason' => 'pragma-rebindable-syntax') if flags.include?(:rebindable_syntax)

    imports = src.prelude_imports
    explicit = imports.reject { |_, pkg| pkg }
    cpp = Haskell.cpp_depths(src.code_texts)
    # An explicit Prelude import under a preprocessor conditional serves
    # its branch only; the other branches relied on the implicit import
    # (the conditional one usually hides a name the module defines, so a
    # bare import over the whole module would clash). Each branch without
    # a Prelude import gets the preamble, an `#else` branch being added
    # when the conditional has none; a branch holding a module header is
    # a stub and stays as it is.
    in_cpp = explicit.any? { |line, _| cpp[line].positive? }
    if explicit.any? { |line, _| cpp[line].zero? }
      r['flags'] = ['prelude-import-in-cpp'] if in_cpp
      return r.merge('status' => 'skipped', 'reason' => 'explicit-prelude-import')
    end
    if in_cpp
      slines = src.stripped[0].lines
      header_lines = slines.each_index.select { |i| slines[i].match?(/\A\s*module\s+[A-Z]/) } +
                     Haskell.headers(src.stripped[0]).map { |hd| hd.where_pos && src.code_line_of_pos(hd.where_pos) }.compact
      branches = Haskell.incomplete_prelude_branches(src.code_texts, explicit.map(&:first), header_lines)
      return r.merge('status' => 'skipped', 'reason' => 'conditional-prelude-import-complete') if branches == :complete
      return r.merge('status' => 'hand', 'reason' => "conditional-prelude-import-#{branches.to_s.tr('_', '-')}") if branches.is_a?(Symbol)

      r['flags'] = src.flags.map { |x| x.to_s.tr('_', '-') } + ['conditional-prelude-import']
      r['qualified-prelude'] = true if Haskell.qualified_prelude_refs?(src.stripped[0])
      return r.merge('status' => 'insert', 'line' => src.file_line(branches[0][0]) + 1, 'source' => src, 'branches' => branches)
    end

    points = src.insertion_points
    f = (r['flags'] || []) + src.flags.map { |x| x.to_s.tr('_', '-') }
    f << 'package-qualified-prelude-import' unless imports.empty?
    f << 'header-per-branch' if points.is_a?(Array) && points.size > 1
    r['flags'] = f unless f.empty?
    if points.is_a?(Symbol)
      return r.merge('status' => 'hand', 'reason' => points.to_s.tr('_', '-'))
    end
    # A module that re-exports `module Prelude` must import the whole
    # Prelude: it gets the plain import, which collect leaves alone.
    if src.flags.include?(:reexports_prelude)
      return r.merge('status' => 'insert', 'line' => src.file_line(points[0][0]) + 1, 'blank' => points[0][1],
                     'source' => src, 'points' => points, 'whole-prelude' => true)
    end

    # happy before 2.1 writes Prelude.map, Prelude.False and the like into
    # the parser it generates, so every grammar header gets the line.
    r['qualified-prelude'] = true if Haskell.qualified_prelude_refs?(src.stripped[0]) || path.end_with?('.y')

    r.merge('status' => 'insert', 'line' => src.file_line(points[0][0]) + 1, 'blank' => points[0][1], 'source' => src, 'points' => points)
  end

  def self.summarize(results, key = 'status')
    counts = Hash.new(0)
    results.each { |r| counts[[r[key], r['reason']].compact.join(': ')] += 1 }
    counts.sort_by { |k, v| [-v, k] }.each { |k, v| printf("  %6d  %s\n", v, k) }
    flags = Hash.new(0)
    results.each { |r| (r['flags'] || []).each { |f| flags[f] += 1 } }
    flags.sort_by { |k, v| [-v, k] }.each { |k, v| printf("  %6d  flag %s\n", v, k) }
  end

  def self.write_json(file, data)
    return unless file

    File.write(file, JSON.pretty_generate(data))
  end

  # ---- commands ----------------------------------------------------------

  def self.cmd_preamble(_args)
    homes = Homes.load
    homes.preamble_items.each { |mod, items| puts Format.import_line(mod, items) }
  end

  def self.cmd_insert(args, write:)
    opts = { skip: File.join(__dir__, 'skip.txt'), json: nil }
    OptionParser.new do |o|
      o.on('--skip FILE') { |v| opts[:skip] = v }
      o.on('--json FILE') { |v| opts[:json] = v }
    end.parse!(args)
    abort 'imports.rb: no directories given' if args.empty?

    homes = Homes.load
    preamble = homes.preamble_items.flat_map { |mod, items| Format.import_line(mod, items) }
    skip = load_skip(opts[:skip])
    packages = PackageIndex.new(args)
    includes = IncludeIndex.new(args)
    results = sources(args).map do |f|
      begin
        classify(f, skip, packages, preamble, includes)
      rescue StandardError => e
        { 'path' => rel(f), 'status' => 'hand', 'reason' => "error: #{e.message[0, 80]}" }
      end
    end
    if write
      results.each do |r|
        next unless r['status'] == 'insert'

        src = r.delete('source')
        points = r.delete('points')
        branches = r.delete('branches')
        block = r['qualified-prelude'] ? preamble + [QUALIFIED_LINE] : preamble
        block = ['import Prelude  -- re-exported whole'] if r['whole-prelude']
        src.write(branches ? src.insert_branch_blocks(branches, block) : src.insert_lines(points, block))
        r['status'] = r['whole-prelude'] ? 'inserted-whole-prelude' : 'inserted'
      end
    else
      results.each { |r| r.delete('source'); r.delete('points'); r.delete('branches') }
    end
    puts "#{write ? 'insert' : 'analyze'}: #{results.size} files"
    summarize(results)
    write_json(opts[:json], { 'command' => write ? 'insert' : 'analyze', 'dirs' => args.map { |d| rel(d) },
                              'preamble_lines' => preamble.size, 'files' => results })
  end

  def self.cmd_revert(args)
    homes = Homes.load
    preamble = homes.preamble_items.flat_map { |mod, items| Format.import_line(mod, items) }
    n = 0
    sources(args).each do |f|
      src = Source.new(f)
      found = src.find_block(preamble + [QUALIFIED_LINE]) || src.find_block(preamble)
      next unless found

      # One block per header branch.
      while found
        src.write(src.replace_block(found[0], found[1], []))
        src = Source.new(f)
        found = src.find_block(preamble + [QUALIFIED_LINE]) || src.find_block(preamble)
      end
      n += 1
    end
    puts "revert: removed the preamble from #{n} files"
  end

  # Replaces every copy of the block (one per header branch) by the lines.
  def self.replace_all(src, found, block, lines)
    path = src.path
    while found
      src.write(src.replace_block(found[0], found[1], lines))
      src = Source.new(path)
      found = src.find_block(block)
    end
  end

  def self.cmd_collect(args)
    opts = { layout: nil, dumps: [], missing: 'keep', json: nil, build_root: '_build-lateccs',
             tests_root: ROOT, dry_run: false }
    OptionParser.new do |o|
      o.on('--layout KIND', %w[hadrian testsuite cabal]) { |v| opts[:layout] = v }
      o.on('--dumps DIR') { |v| opts[:dumps] << v }
      o.on('--missing MODE', %w[keep bare revert]) { |v| opts[:missing] = v }
      o.on('--json FILE') { |v| opts[:json] = v }
      o.on('--build-root DIR') { |v| opts[:build_root] = v }
      o.on('--tests-root DIR') { |v| opts[:tests_root] = v }
      o.on('--dry-run', 'Report what collect would write, writing nothing') { opts[:dry_run] = true }
    end.parse!(args)
    abort 'imports.rb: --layout and --dumps are required' unless opts[:layout] && !opts[:dumps].empty?
    abort 'imports.rb: no directories given' if args.empty?

    homes = Homes.load
    preamble = homes.preamble_items.flat_map { |mod, items| Format.import_line(mod, items) }
    index = DumpIndex.new(opts[:dumps])
    includes = IncludeIndex.new(args)
    collector = Collector.new(homes)
    packages = PackageIndex.new(args)
    results = []
    sources(args).each do |f|
      src = Source.new(f)
      qualified = src.find_block(preamble + [QUALIFIED_LINE])
      found = qualified || src.find_block(preamble)
      next unless found

      r = { 'path' => rel(f), 'module' => src.module_name }
      r['qualified-prelude'] = true if qualified
      dumps, how =
        case opts[:layout]
        when 'hadrian'
          c = packages.cabal_for(f)
          index.hadrian(src, ROOT, c&.dir)
        when 'testsuite' then index.testsuite(src, opts[:tests_root])
        when 'cabal'
          c = packages.cabal_for(f)
          c ? index.cabal(src, c) : [[], :no_cabal]
        end
      r['how'] = how.to_s
      # A template's dump carries the including module's name; without
      # one, the bare import keeps every includer compiling.
      # A module whose own Prelude import sits under a conditional was
      # compiled without the preamble in the branch the build takes: with
      # no usable dump it needs the bare import, whatever the mode.
      cpp = Haskell.cpp_depths(src.code_texts)
      conditional = src.prelude_imports.reject { |_, pkg| pkg }.any? { |line, _| cpp[line].positive? }
      if dumps.empty? && ((includes.included?(f) && src.header&.where_pos) || conditional)
        r['template'] = true if includes.included?(f)
        missing = 'bare'
      else
        missing = opts[:missing]
      end
      r['dumps'] = dumps.map { |d| rel(d) }
      imports = dumps.empty? ? nil : (collector.collect(dumps) rescue (r['error'] = $!.message[0, 120]; :bad))
      if imports == :bad
        r['status'] = 'bad-dump'
        results << r
        next
      end
      if imports.nil?
        r['status'] = 'missing'
        r['how'] = 'dump-without-preamble' unless dumps.empty?
        missing = 'bare' if !dumps.empty? && missing == 'revert'
        case missing
        when 'bare'
          replace_all(src, found, qualified ? preamble + [QUALIFIED_LINE] : preamble, ["import Prelude  #{MARKER}"]) unless opts[:dry_run]
          r['status'] = 'bare'
        when 'revert'
          replace_all(src, found, qualified ? preamble + [QUALIFIED_LINE] : preamble, []) unless opts[:dry_run]
          r['status'] = 'reverted'
        end
      else
        lines = []
        # The module's own imports: the stripped code with the preamble's
        # own lines blanked, so that they are not taken for the module's.
        block_code_lines = src.code_lines.each_index.select { |k| (found[0]...(found[0] + found[1])).cover?(src.code_lines[k][0]) }
        own_code = src.stripped[0].lines.each_with_index.map { |l, k| block_code_lines.include?(k) ? "\n" : l }.join
        cpp = Haskell.cpp_depths(src.code_texts)
        homes.modules.each do |mod|
          next unless imports[mod]

          own = Haskell.imports_of(own_code, mod)
          if own.any? { |line, kind, _| kind == :bare && cpp[line].zero? }
            r['redundant'] = (r['redundant'] || []) << mod
            next
          end
          # A name the module's own import list of the same home already
          # carries (unconditionally) would be imported twice.
          # A name the module's own import list carries is covered: a parent
          # with all its children (`T(..)`), with the children it names, or on
          # its own; the preamble line keeps the children that are not.
          covered = {}
          own.select { |line, kind, text| kind == :list && text && cpp[line].zero? }
             .flat_map { |_, _, text| Dump.new("import #{mod} (#{text})").entries.first&.items || [] }
             .each do |it|
            name, children, = Dump.split_item(it) rescue next
            covered[name] = if children == :all || covered[name] == :all then :all
                            else (covered[name] || []) + (children || [])
                            end
          end
          items = imports[mod].filter_map do |it|
            name, children, = Dump.split_item(it)
            next it unless covered.key?(name)
            next nil if covered[name] == :all || children.nil? || children == :all

            rest = children - covered[name]
            rest.empty? ? nil : homes.item_text(name, rest)
          end
          # A whole import with `hiding` provides every name but the hidden
          # ones; a preamble line keeps only those. (Both compilers then
          # attribute each use the same way: the bootstrap prefers the whole
          # import, stage 1 the list, and neither sees a redundant line.)
          hiding = own.select { |line, kind, text| kind == :hiding && text && cpp[line].zero? }
          unless hiding.empty?
            hidden = hiding.flat_map { |_, _, text| Dump.new("import #{mod} (#{text})").entries.first&.items || [] }
                           .map { |it| Dump.split_item(it)[0] rescue nil }.compact.to_set
            items = items.select { |it| hidden.include?(Dump.split_item(it)[0]) }
          end
          if items.empty?
            r['redundant'] = (r['redundant'] || []) << mod
            next
          end
          lines.concat(Format.import_line(mod, items))
        end
        if qualified
          q = collector.qualified_prelude(dumps)
          unless q.empty?
            lines.concat(Format.import_line('qualified Prelude', q))
            imports['qualified Prelude'] = q
          end
        end
        replace_all(src, found, qualified ? preamble + [QUALIFIED_LINE] : preamble, lines) unless opts[:dry_run]
        r['status'] = lines.empty? ? 'empty' : 'collected'
        r['imports'] = imports
      end
      results << r
    end
    puts "collect: #{results.size} files with the preamble"
    summarize(results)
    summarize(results, 'how')
    write_json(opts[:json], { 'command' => 'collect', 'layout' => opts[:layout], 'dirs' => args.map { |d| rel(d) },
                              'files' => results })
  end

  # The JSON files of insert and collect runs, in order: a file's last
  # record wins, so a run that collected what an earlier run left is
  # reported once, by its final state.
  def self.cmd_report(args)
    by_path = {}
    args.each do |f|
      JSON.parse(File.read(f))['files'].each do |r|
        prev = by_path[r['path']]
        r = prev.merge(r) if prev && !r.key?('how') && prev.key?('how') && r['status'] == 'already'
        by_path[r['path']] = r
      end
    end
    files = by_path.values
    puts "files: #{files.size}"
    summarize(files)
    collected = files.select { |r| r.key?('how') }
    return if collected.empty?

    puts 'by lookup:'
    summarize(collected, 'how')
    names = Hash.new(0)
    mods = Hash.new(0)
    collected.each do |r|
      (r['imports'] || {}).each do |mod, items|
        mods[mod] += 1
        items.each { |it| names[Dump.split_item(it)[0]] += 1 }
      end
    end
    puts 'preamble modules kept, by files:'
    mods.sort_by { |k, v| [-v, k] }.each { |k, v| printf("  %6d  %s\n", v, k) }
    puts 'names most imported (top 40):'
    names.sort_by { |k, v| [-v, k] }.first(40).each { |k, v| printf("  %6d  %s\n", v, k) }
    puts "modules needing no Prelude name: #{collected.count { |r| r['status'] == 'empty' }}"
    puts "with a qualified Prelude import: #{collected.count { |r| (r['imports'] || {}).key?('qualified Prelude') }}"
    hand = files.select { |r| %w[hand missing bare bad-dump].include?(r['status']) }
    puts "hand work: #{hand.size}"
    hand.group_by { |r| r['reason'] || r['status'] }.sort_by { |_, v| -v.size }.each do |k, v|
      printf("  %6d  %s\n", v.size, k)
    end
  end

end

cmd = ARGV.shift
case cmd
when 'preamble' then PreludeImports.cmd_preamble(ARGV)
when 'analyze' then PreludeImports.cmd_insert(ARGV, write: false)
when 'insert' then PreludeImports.cmd_insert(ARGV, write: true)
when 'collect' then PreludeImports.cmd_collect(ARGV)
when 'revert' then PreludeImports.cmd_revert(ARGV)
when 'report' then PreludeImports.cmd_report(ARGV)
else
  abort 'Usage: imports.rb (preamble|analyze|insert|collect|revert|report) ...'
end
