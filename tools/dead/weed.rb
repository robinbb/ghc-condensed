#!/usr/bin/env ruby
# frozen_string_literal: true
# Dead-code pass 2 (TODO.md, "Dead code"): weeder over the whole compiler.
#
# weeder reads the HIE files tools/dead/hie.rb writes for the ghc library
# and the ghc executable, and reports every top-level declaration (values,
# types, constructors, fields) not reachable from the roots: the ghc
# executable's main, everything the GHC module and the plugin interface
# (GHC.Plugins, GHC.Tc.Plugin, GHC.Driver.Plugins) export (weeder takes a
# root module's exports from its HIE file, re-exports and `T(..)` children
# included), every instance, and the native code generators' register
# tables, kept whole (the user, 2026-12-21).
#
# weeder sees only the code the one configuration it was given compiles,
# so a text check stands beside it. A finding stays live when its name
# occurs, outside comments, strings, export lists and imports, in a live
# root weeder does not read (haddock-api and the four corpus packages that
# link ghc), in the primop tables Hadrian generates for #include (weeder
# reads a module's own file only, so a use in included code is invisible
# to it), or in compiler/ or ghc/ on a line inside a CPP conditional (a use
# in a branch this build does not take). Such a finding is added
# to weeder's roots and weeder runs again, so what it uses is live too,
# until nothing changes. Then the same with the test roots (the
# testsuite and the tools only it uses) keeping names alive: what is dead
# even so is class (a), what only the test roots keep is class (b).
#
# Text can only over-count uses (a name clash keeps a dead declaration),
# so a finding is a candidate whose deletion the build then confirms.
# Findings in generated files, and those defined in included primop tables
# (weeder reports them at the including module with the table's line), are
# listed apart: they are deleted at their source (a happy grammar's %name,
# genprimopcode) or not at all.
#
# Usage: ruby tools/dead/weed.rb [WEEDER]
# Writes _build-work/dead/weed.tsv and prints the report.
require 'fileutils'
require 'set'
require 'open3'
require_relative 'text'

ROOT = File.expand_path('../..', __dir__)
Dir.chdir(ROOT)
OUT = File.join(ROOT, '_build-work', 'dead')
HIE_DIRS = %w[_build-work/dead/hie/compiler/hie _build-work/dead/hie/ghc/hie].freeze
WEEDER = ARGV[0] || Dir.glob('external-packages/dist/*/build/x86_64-linux/*/weeder-*/x/weeder/build/weeder/weeder')
                       .max_by { |f| File.mtime(f) }
abort 'no weeder binary' unless WEEDER && File.executable?(WEEDER)

SRC_EXT = /\.(hs|hs-boot|lhs|y|x|hsc)\z/
SCOPE = %w[compiler ghc].freeze
LIVE_ROOTS = %w[utils/haddock/haddock-api utils/haddock/driver
                external-packages/weeder external-packages/hie-bios
                external-packages/doctest
                external-packages/vendored/ghc-tags-core].freeze
TEST_ROOTS = %w[testsuite utils/check-exact utils/check-ppr utils/count-deps
                utils/dump-decls linters/lint-codes].freeze
GENERATED = %r{\A_build-lateccs/}

def files_under(roots)
  roots.flat_map do |r|
    next [] unless File.exist?(r)
    `git ls-files -- #{r}`.lines.map(&:chomp).select { |f| f =~ SRC_EXT && File.file?(f) }
  end.uniq
end

masked = {}
read = lambda do |f|
  masked[f] ||= begin
    s = File.binread(f).force_encoding('UTF-8').scrub
    f =~ /\.(y|x)\z/ ? s : mask_header(mask(s))
  end
end

# The lines of a file weeder does not read: inside a CPP conditional, #if
# to its #endif, and a pattern synonym's definition (weeder misses a use
# in its view pattern, as `isIntegerFormat` in `IntegerFormat`'s).
cpp_lines = lambda do |f|
  depth = 0
  set = Set.new
  in_patsyn = false
  File.binread(f).force_encoding('UTF-8').scrub.each_line.with_index do |l, i|
    in_patsyn = l =~ /\Apattern\s/ && l !~ /::/ if l =~ /\A\S/
    if l =~ /\A\s*#\s*if/
      depth += 1
    elsif l =~ /\A\s*#\s*endif/
      depth -= 1 if depth.positive?
    elsif depth.positive? || in_patsyn
      set << i + 1
    end
  end
  set
end

def name_regex(n)
  if n =~ /\A[A-Za-z_][\w']*\z/
    /(?<![\w'])#{Regexp.escape(n)}(?![\w'])/
  else
    sym = '[!#$%&*+./<=>?@\\\\^|~:-]'
    /(?<!#{sym})#{Regexp.escape(n)}(?!#{sym})/
  end
end

# occurrences of names in files: name -> [[file, line], ...]; a name at the
# start of a line is a definition or a signature, not a use
def occurrences(files, names, read, only = nil)
  occ = Hash.new { |h, k| h[k] = [] }
  return occ if names.empty?
  idents, ops = names.partition { |n| n =~ /\A[A-Za-z_][\w']*\z/ }
  idents = idents.to_set
  op_res = ops.map { |n| [n, name_regex(n)] }
  files.each do |f|
    keep = only&.call(f)
    next if keep&.empty?
    read.(f).each_line.with_index do |l, i|
      next if keep && !keep.include?(i + 1)
      l.scan(IDENT) do |(t)|
        next unless idents.include?(t)
        next if $~.begin(0).zero?
        occ[t] << [f, i + 1]
      end
      op_res.each do |n, re|
        l.scan(re) { occ[n] << [f, i + 1] unless $~.begin(0).zero? || l =~ /\A\(#{Regexp.escape(n)}\)/ }
      end
    end
  end
  occ
end

Finding = Struct.new(:unit, :file, :line, :col, :name) do
  def module_name
    rel = file.sub(%r{\A_build-lateccs/stage1/compiler/build/(autogen/)?}, '')
              .sub(%r{\A(compiler|ghc)/}, '')
    rel.sub(/\.(hs|lhs|y|x|hsc)\z/, '').tr('/', '.')
  end

  def key = "#{module_name}.#{name}"
end

def toml_str(s) = '"' + s.gsub('\\', '\\\\\\\\').gsub('"', '\\"') + '"'

# a POSIX regex matching exactly the string s
def posix_exact(s)
  '^' + s.chars.map do |c|
    case c
    when /[\w']/ then c
    when '\\' then '\\\\'
    when '^' then '\\^'
    when ']' then '[]]'
    else "[#{c}]"
    end
  end.join + '$'
end

ROOT_MODULES = ['^GHC$', '^GHC\.Plugins$', '^GHC\.Tc\.Plugin$', '^GHC\.Driver\.Plugins$'].freeze
# x0..x31, d0..d31 and the named registers, with the table builders
REGISTER_TABLES = '^GHC\.CmmToAsm\.(AArch64|RV64|LA64)\.Instr\.' \
                  '([xd][0-9]+|_[xd]|zero|ra|sp|gp|tp|fp|tmp)$'

def run_weeder(extra_roots, tag)
  cfg = File.join(OUT, "weeder-#{tag}.toml")
  roots = ['^Main\.main$', REGISTER_TABLES] + extra_roots.sort.map { |k| posix_exact(k) }
  File.write(cfg, <<-TOML)
roots = [ #{roots.map { |r| toml_str(r) }.join(",\n          ")} ]
type-class-roots = true
unused-types = true
root-modules = [ #{ROOT_MODULES.map { |r| toml_str(r) }.join(', ')} ]
  TOML
  dirs = HIE_DIRS.flat_map { |d| ['--hie-directory', d] }
  out, err, = Open3.capture3(WEEDER, '--config', cfg, *dirs, '-N')
  warn err unless err.strip.empty?
  out.lines.filter_map do |l|
    next unless l =~ /\A(\S+): (.+?):(\d+):(\d+): (.+)\n?\z/
    Finding.new($1, $2, $3.to_i, $4.to_i, $5)
  end
end

scope_files = files_under(SCOPE)
# A file outside the compiler can use a compiler declaration only if it
# imports one of the ghc library's modules (a register name `x1` in a test
# program is a variable).
lib_modules = `git grep -h -E '^module +[A-Z]' -- libraries`.scan(/^module +([\w.]+)/).flatten.to_set
ghc_modules = files_under(['compiler']).filter_map do |f|
  f[%r{\Acompiler/(.+)\.(hs|lhs|y|x|hsc)\z}, 1]&.tr('/', '.')
end.to_set - lib_modules
IMPORT = /^import\s+(?:\{-#\s*SOURCE\s*#-\}\s*)?(?:safe\s+)?(?:qualified\s+)?(?:"[^"]*"\s+)?([A-Z][\w.]*)/
links_ghc = lambda do |f|
  File.binread(f).force_encoding('UTF-8').scrub.scan(IMPORT).flatten.any? { |m| ghc_modules.include?(m) }
end
live_files = files_under(LIVE_ROOTS).select(&links_ghc)
# the tables are included into a module, so a use there needs no export
included = Dir.glob('_build-lateccs/stage1/compiler/build/**/*.hs-incl')
test_files = files_under(TEST_ROOTS).select(&links_ghc)
in_cpp = Hash.new { |h, f| h[f] = cpp_lines.(f) }

# Runs weeder to a fixpoint: a finding with a use in `keep_files` or on a
# CPP line of the scope becomes a root. Returns the findings and the
# names kept, with the reason.
# Only an exported name can be used from another module (a test's variable
# `node` is not the module's unexported helper).
exports = Hash.new do |h, file|
  text = mask(File.binread(file).force_encoding('UTF-8').scrub)
  own = text[/^module\s+([\w.]+)/, 1].to_s
  list = text[/^module\s+[\w.]+\s*(\(.*?\))?\s*where\b/m, 1]
  # an export list completed by #include (the primop tables) exports all
  h[file] = if list.nil? || list =~ /\bmodule\s+#{Regexp.escape(own)}\b|^#\s*include/ then :all
            else list.scan(/[A-Za-z_][\w']*|\([^)\sA-Za-z]+\)/).map { |x| x.delete('()') }.to_set
            end
end
exported = ->(fd) { (e = exports[fd.file]) == :all || e.include?(fd.name) }

fixpoint = lambda do |keep_files, tag, seed|
  roots = seed.dup
  kept = {}
  round = 0
  loop do
    round += 1
    found = run_weeder(roots.keys, "#{tag}#{round}")
    names = found.map(&:name).uniq
    ext = occurrences(keep_files, names, read)
    inc = occurrences(included, names, read)
    cpp = occurrences(scope_files, names, read, ->(f) { in_cpp[f] })
    added = 0
    found.each do |fd|
      next if roots.key?(fd.key)
      exp = exported.(fd)
      other = cpp[fd.name].find { |f, l| f == fd.file ? l != fd.line : exp }
      why = if exp && ext.key?(fd.name) then "use: #{ext[fd.name].first.join(':')}"
            elsif inc.key?(fd.name) then "use: #{inc[fd.name].first.join(':')}"
            elsif other then "cpp: #{other.join(':')}"
            end
      next unless why
      roots[fd.key] = why
      kept[fd.key] = [fd, why]
      added += 1
    end
    warn "#{tag} round #{round}: #{found.size} findings, #{added} kept"
    return [found, kept, roots] if added.zero?
  end
end

live_found, live_kept, live_roots = fixpoint.(live_files, 'live', {})
all_found, test_kept, = fixpoint.(live_files + test_files, 'all', live_roots)

class_a = all_found.map(&:key).to_set
# a finding whose line does not name it was defined in an included table
generated = lambda do |fd|
  fd.file =~ GENERATED || !File.readlines(fd.file)[fd.line - 1].to_s.include?(fd.name)
end
rows = live_found.map do |fd|
  cls = class_a.include?(fd.key) ? 'a' : 'b'
  gen = generated.(fd) ? 'generated' : 'source'
  [cls, gen, fd]
end

FileUtils.mkdir_p(OUT)
File.open(File.join(OUT, 'weed.tsv'), 'w') do |io|
  rows.sort_by { |c, g, fd| [c, g, fd.file, fd.line] }.each do |c, g, fd|
    io.puts [c, g, fd.module_name, fd.name, "#{fd.file}:#{fd.line}"].join("\t")
  end
  live_kept.each_value { |fd, why| io.puts ['live', generated.(fd) ? 'generated' : 'source', fd.module_name, fd.name, "#{fd.file}:#{fd.line}", why].join("\t") }
end

count = ->(rs) { rs.size }
puts "weeder: #{WEEDER}"
puts "kept live by text: #{live_kept.size} (#{live_kept.values.count { |_, w| w.start_with?('use') }} used outside weeder's view, #{live_kept.values.count { |_, w| w.start_with?('cpp') }} on CPP lines)"
%w[a b].each do |c|
  rs = rows.select { |cl, _, _| cl == c }
  src = rs.select { |_, g, _| g == 'source' }
  puts "class (#{c}): #{count.(rs)} declarations, #{src.size} in sources, #{rs.size - src.size} generated, in #{src.map { |_, _, fd| fd.file }.uniq.size} files"
end
