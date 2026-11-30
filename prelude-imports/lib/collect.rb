# frozen_string_literal: true

require 'set'
require_relative 'dump'
require_relative 'cabal'

module PreludeImports
  # Finds the dump of a source file among the `.imports` files a build
  # wrote, by the layout of the build: Hadrian (one build directory per
  # package and stage), the testsuite (one `.run` directory per test) or
  # cabal (one directory per component under dist).
  class DumpIndex
    attr_reader :by_module

    def initialize(dirs)
      @by_module = Hash.new { |h, k| h[k] = [] }
      @by_test = Hash.new { |h, k| h[k] = [] }
      dirs.each do |d|
        Dir.glob(File.join(d, '**', '*.{imports,imports-boot}'), File::FNM_DOTMATCH).each do |f|
          base = File.basename(f)
          boot = base.end_with?('.imports-boot')
          mod = base.sub(/\.imports(-boot)?\z/, '')
          @by_module[[mod, boot]] << f
          # A testsuite dump: <tmp>/test   spaces/<test dir>/<test>.run/M.imports
          next unless (m = f.match(%r{/test   spaces/(.*)/([^/]+)\.run/[^/]+\z}))

          @by_test[[mod, boot, m[1]]] << [m[2], f]
        end
      end
    end

    def candidates(mod, boot)
      @by_module[[mod, boot]]
    end

    # Hadrian: the dump of a source lives under
    # <build-root>/stage<N>/<package dir>/build/, stage 1 preferred.
    def hadrian(source, repo_root, pkg_dir)
      # A source outside any package is a script Hadrian never compiles.
      return [[], :no_cabal] unless pkg_dir

      rel = File.expand_path(pkg_dir).delete_prefix(File.expand_path(repo_root) + '/')
      # A Main module's dump is the package's executable's; a test driver or
      # fixture named Main under the same package would take it wrongly
      # (hpc-bin's inputs did in phase 0), so a Main source must sit in
      # an executable stanza's source directory.
      if source.module_name == 'Main'
        cabal_file = Dir.glob(File.join(pkg_dir, '*.cabal')).first
        cabal = cabal_file && Cabal.new(cabal_file)
        src_rel = File.expand_path(source.path).delete_prefix(File.expand_path(pkg_dir) + '/')
        return [[], :no_dump] unless cabal && cabal.stanzas_for(src_rel, main: true).any? { |st| st.kind == 'executable' }
      end
      cands = source.module_names.flat_map { |m| candidates(m, source.boot?) }
      cands = cands.select { |f| f.include?("/#{rel}/build/") }
      return [[], :no_dump] if cands.empty?

      stage1 = cands.select { |f| f.include?('/stage1/') }
      chosen = stage1.empty? ? cands : stage1
      how = stage1.empty? ? :stage0_dump : (chosen.size > 1 ? :union : :dump)
      [chosen, how]
    end

    # The testsuite: dumps sit in <...>/<test dir>/<test>.run/. A dump
    # whose run directory is named after the source's basename is the
    # source's own; otherwise every dump of that module in the test
    # directory (or in a parent directory, for tests that copy
    # subdirectories) is taken, their names united, except the dumps of run
    # directories named after another source there. Paths are relative to
    # root, the repository root, which is how the run directories mirror
    # the tree.
    def testsuite(source, root)
      rel_dir = File.dirname(File.expand_path(source.path)).delete_prefix(File.expand_path(root) + '/')
      base = File.basename(source.path).sub(/\.[^.]+\z/, '')
      dir = rel_dir
      loop do
        here = source.module_names.flat_map { |m| @by_test[[m, source.boot?, dir]] }
        unless here.empty?
          own = here.select { |run, _| run == base }.map(&:last)
          return [own, :dump] unless own.empty?

          # A module other than Main can only come from the file of its
          # name, so every dump of it in the directory is this source's,
          # wherever the test that compiled it ran. A Main module may be
          # any file: a run directory named after another source holds
          # that source's Main, not this one's.
          others = here.reject do |run, _|
            source.module_name == 'Main' &&
              Dir.glob(File.join(root, dir, "#{run}.*")).any? { |g| Source.kind_of(g) }
          end.map(&:last)
          return [others, others.size == 1 ? :dump : :union] unless others.empty?
        end
        break unless dir.include?('/')

        dir = File.dirname(dir)
      end
      [[], :no_dump]
    end

    # cabal: dumps sit under <dist>/.../<pkg>-<ver>/<component dir>/.
    def cabal(source, cabal)
      pkg = "#{cabal.name}-#{cabal.version}"
      cands = source.module_names.flat_map { |m| candidates(m, source.boot?) }.select { |f| f.include?("/#{pkg}/") }
      return [[], :no_dump] if cands.empty?

      rel = File.expand_path(source.path).delete_prefix(File.expand_path(cabal.dir) + '/')
      stanzas = cabal.stanzas_for(rel, main: source.module_name == 'Main')
      dirs = stanzas.map { |s| Cabal.component_dir(s) }.compact
      mine = cands.select { |f| dirs.any? { |d| f.include?("/#{pkg}/#{d}/") } }
      return [mine, mine.size == 1 ? :dump : :union] unless mine.empty?
      # A Main outside every stanza (a Setup.hs) has no dump of its own, and
      # a Main whose own component left no dump takes none of the other
      # components' Mains: those are other programs.
      return [[], :no_dump] if source.module_name == 'Main'

      [cands, cands.size == 1 ? :dump : :union]
    end
  end

  # What the dumps say a preamble module's import should carry: the union
  # over the dumps, restricted to the names the preamble line offered.
  class Collector
    def initialize(homes)
      @homes = homes
      @scopes = homes.modules.to_h { |m| [m, homes.scope_for(m)] }
    end

    # The items of the `import qualified Prelude` line, united over dumps.
    def qualified_prelude(dump_paths)
      items = []
      dump_paths.each do |p|
        e = Dump.read(p).entries.find { |x| x.module == 'Prelude' && x.qualified && x.as.nil? && !x.source }
        items.concat(e.items) if e&.items
      end
      Format.sort_items(items.uniq)
    end

    # mod -> items (texts) for every preamble module with something kept;
    # nil when no dump mentions a preamble module at all, which means the
    # module was compiled without the preamble (a template included by a
    # module the dump is named after) and the dump says nothing.
    def collect(dump_paths, modules = @homes.modules, require_all: true)
      kept = {}
      seen = false
      dump_paths.each do |p|
        dump = Dump.read(p)
        # The preamble leaves an entry for every home, if only `import M ()`;
        # a module's own imports never cover them all. A block reduced by
        # hand left entries for its homes alone (require_all false).
        seen ||= require_all ? modules.all? { |m| dump.plain_entry(m) } : modules.any? { |m| dump.plain_entry(m) }
        modules.each do |mod|
          entry = dump.plain_entry(mod)
          next unless entry&.items

          entry.items.each do |item|
            name, children, = Dump.split_item(item)
            scope = @scopes[mod]
            slot = (kept[mod] ||= {})
            if children.nil?
              slot[name] = nil if scope[:plain].include?(name) || (scope[:parents].include?(name) && !slot.key?(name))
            elsif scope[:parents].include?(name)
              offered = scope[:children][name]
              cs = children == :all ? :all : children.select { |c| offered.include?(c) }
              slot[name] = merge_children(slot[name], cs, offered)
            elsif scope[:plain_by_parent].key?(name)
              # `Num(fromInteger)` for a plainly listed fromInteger
              used = children == :all ? scope[:plain_by_parent][name] : children.select { |c| scope[:plain].include?(c) }
              used.each { |c| slot[c] = nil }
            end
          end
        end
      end
      return nil unless seen

      kept.each_with_object({}) do |(mod, slot), out|
        items = slot.map do |name, children|
          # `T(..)` in the dump means every child the module imports from
          # this home was used; the preamble offered only this home's share
          # of the children (the rest come from earlier homes), so that
          # share is written out rather than `(..)`, which would import the
          # other homes' children a second time.
          if children.nil? || (children.is_a?(Array) && children.empty?) then @homes.item_text(name, [])
          elsif children == :all then @homes.item_text(name, Format.sort_items(@scopes[mod][:children][name].to_a))
          else @homes.item_text(name, Format.sort_items(children))
          end
        end
        out[mod] = Format.sort_items(items) unless items.empty?
      end
    end

    def merge_children(old, new, _offered)
      return :all if old == :all || new == :all

      ((old || []) + new).uniq
    end

    # Drops from collected items the names another unqualified import of
    # the same module in the source (outside the block at `block`, given
    # as [line, count]) already brings in: a bare import, a hiding import
    # that does not hide the name, or a list naming it, plain or under its
    # parent (a supplement's names are all plain or children). The dump
    # merges every import of a module into one line, so it cannot tell
    # whether the module's own import provided the name.
    def drop_redundant(imports, source, block)
      stripped = source.stripped[0]
      # an import under a preprocessor conditional serves one branch only;
      # the block's position is in file lines, the imports' in code lines
      # (they differ in a literate source), so the block is mapped first
      cpp = Haskell.cpp_depths(source.code_texts)
      block_code = source.code_lines.each_index.select { |k| (block[0]...(block[0] + block[1])).cover?(source.code_lines[k][0]) }
      skip = ->(line) { block_code.include?(line) || cpp[line].to_i.positive? }
      # A whole Prelude import provides every name the Prelude exports.
      prelude_whole = (['Prelude'] + Homes.load.prelude_reexporters).flat_map { |m| Haskell.imports_of(stripped, m) }
                                                                     .reject { |line, _, _| skip.call(line) }
                                                                     .select { |_, kind, _| kind != :list }
      imports.each_with_object({}) do |(mod, items), out|
        others = Haskell.imports_of(stripped, mod).reject { |line, _, _| skip.call(line) }
        others += prelude_whole if mod != 'Prelude'
        kept = items.reject do |item|
          name, = Dump.split_item(item)
          bare = name.delete_prefix('(').delete_suffix(')')
          others.any? do |line, kind, list|
            next false if prelude_whole.any? { |pl, _, _| pl == line } && mod != 'Prelude' && !prelude_names.include?(bare)

            case kind
            when :bare then true
            when :hiding then list.nil? || !covers?(list, bare)
            when :list then list && covers?(list, bare)
            end
          end
        end
        out[mod] = kept unless kept.empty?
      end
    end

    # The names the Prelude exports, from the main homes table.
    def prelude_names
      @prelude_names ||= Homes.load.names
    end

# Whether an import list provides a name: by naming it, alone or as a
# child, or by naming its parent with every child (`IsString(..)`), which
# GHC credits with the use before a line naming the method itself.
def covers?(list, bare)
  return true if list_names(list).include?(bare)

  parent = @homes.parent_of(bare)
  !parent.nil? && list.match?(/(?<![\w'.])#{Regexp.escape(parent)}\s*\(\s*\.\.\s*\)/)
end

# Every name an import list mentions, operators without their
# parentheses, children included.
def list_names(list)
      list.scan(/[A-Za-z_][\w']*/).to_set | list.scan(/\(\s*([^\s()]+)\s*\)/).flatten.to_set
    end
  end
end
