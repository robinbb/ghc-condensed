#!/usr/bin/env ruby
# frozen_string_literal: true

# Map every Prelude export to the public base modules that export the same
# entity, and write homes.txt, the table the import tool builds its preamble
# from.
#
# Usage (inside `nix develop`, after `hadrian/build`):
#   ruby prelude-imports/homes.rb --ghc _build-lateccs/stage1/bin/ghc \
#       --also ghc [-o prelude-imports/homes.txt]
#
# --ghc is the compiler whose Prelude defines the entities. --also names a
# second compiler (the bootstrap compiler, whose base compiles stage 0) and
# keeps only the homes that export the same entity under both compilers: a
# module absent from the bootstrap's base, or one that gained an export
# since, cannot serve stage 0. Each compiler's interfaces are read with its
# own `ghc --show-iface`; its ghc-pkg, found beside it, locates base.
#
# The output is a tab-separated table, one line per entity, in the order
# the preamble lists them: the parent (a type, class, or the name itself),
# the child (a constructor or method, or `-`), then the homes in priority
# order, each tagged `:plain` when the module exports the child without its
# parent (Data.List exports the Foldable methods that way). Prelude is
# always the last home. Regenerate by hand when base changes.

require 'optparse'
require 'open3'
require 'set'

# The preamble's priority order, decided in the plan; a Prelude entity is
# imported from the first module here that exports it. Data.Bounded comes
# before Data.Enum because Data.Enum re-exports Bounded with a deprecation.
HOMES = %w[
  Data.List Data.Maybe Data.Either Data.Tuple Data.Bool Data.Char
  Data.Function Data.Functor Control.Monad Control.Applicative
  Data.Foldable Data.Traversable Data.Eq Data.Ord Data.Bounded Data.Enum
  Data.Int Data.Word Data.String Data.Double Data.Float Data.Ratio
  Data.Semigroup Data.Monoid Text.Read Text.Show System.IO
].freeze

# Symbolic names the Prelude exports at the type level; an interface
# export list does not say which namespace a name lives in.
TYPE_OPERATORS = %w[~].freeze

# Prelude exports the preamble never offers: an `if` whose ifThenElse is
# not in scope keeps the built-in meaning (homes-rebindable.txt), so no
# line brings it in.
NOT_OFFERED = %w[ifThenElse].freeze

# The compiler's modules whose whole import provides the Prelude's names
# too (lib/homes.rb reads the line).
REEXPORTERS = %w[GHC.Prelude GHC.Prelude.Basic].freeze

opts = { ghc: nil, also: nil, out: File.join(__dir__, 'homes.txt') }
OptionParser.new do |o|
  o.banner = 'Usage: homes.rb --ghc GHC [--also GHC] [-o FILE]'
  o.on('--ghc PATH', 'The compiler whose Prelude is mapped') { |v| opts[:ghc] = v }
  o.on('--also PATH', 'A second compiler every home must agree with') { |v| opts[:also] = v }
  o.on('-o FILE', 'Output (default prelude-imports/homes.txt)') { |v| opts[:out] = v }
end.parse!
abort 'homes.rb: --ghc is required' unless opts[:ghc]

def run!(*cmd)
  out, err, st = Open3.capture3(*cmd)
  raise "#{cmd.join(' ')} failed:\n#{err}" unless st.success?

  out
end

def which(name)
  return name if name.include?('/')

  ENV['PATH'].split(':').each do |d|
    f = File.join(d, name)
    return f if File.executable?(f)
  end
  raise "#{name} not found on PATH"
end

# One compiler: its ghc, its base's import directory, and the parsed
# export lists of the modules we ask for.
class Compiler
  attr_reader :ghc, :version

  def initialize(ghc)
    @ghc = which(ghc)
    @version = run!(@ghc, '--numeric-version').strip
    ghc_pkg = File.join(File.dirname(@ghc), 'ghc-pkg')
    raise "#{ghc_pkg} not found beside #{@ghc}" unless File.executable?(ghc_pkg)

    dirs = run!(ghc_pkg, '--simple-output', 'field', 'base', 'import-dirs').split
    @base_dir = dirs.find { |d| File.exist?(File.join(d, 'Prelude.hi')) }
    raise "no Prelude.hi under #{dirs.inspect}" unless @base_dir
  end

  def has_module?(mod)
    File.exist?(hi(mod))
  end

  # Parsed export list: [[parent_orig, parent_exported, [child_orig...]]];
  # a plain export is a parent with no children.
  def exports(mod)
    out = run!(@ghc, '--show-iface', hi(mod))
    lines = out.lines.map(&:chomp)
    i = lines.index('exports:')
    raise "no exports section in #{mod}" unless i

    result = []
    lines[(i + 1)..].each do |l|
      break unless l.start_with?('  ')

      entry = l.strip
      if (m = entry.match(/\A(\S+?)(\|)?\{(.*)\}\z/))
        result << [qualify(mod, m[1]), m[2].nil?, m[3].split.map { |c| qualify(mod, c) }]
      else
        result << [qualify(mod, entry), true, []]
      end
    end
    result
  end

  private

  def hi(mod)
    File.join(@base_dir, mod.tr('.', '/') + '.hi')
  end

  # A name defined by the module itself is printed unqualified.
  def qualify(mod, name)
    name.match?(/\A(?:[A-Z][\w']*\.)+[^\s{}]+\z/) ? name : "#{mod}.#{name}"
  end
end

# The occurrence name of an original name: the part after the module
# prefix, which is the longest run of capitalised dotted segments that
# leaves something behind (`GHC.Internal.Base..` is the operator `.`).
def occ(orig)
  m = orig.match(/\A((?:[A-Z][\w']*\.)*)(.+)\z/)
  m[2]
end

# For one compiler: entity key -> homes that provide it, with form.
# Keys are [parent_occ, child_occ_or_nil]; a form is :parent (the key is
# the parent itself), :child (exported under its parent) or :plain.
def homes_for(compiler, homes)
  prelude = compiler.exports('Prelude').reject { |p, _, _| NOT_OFFERED.include?(occ(p)) }
  provided = Hash.new { |h, k| h[k] = {} }
  order = []
  prelude.each do |parent, _exported, children|
    order << [occ(parent), nil]
    children.each { |c| order << [occ(parent), occ(c)] }
  end
  (homes + ['Prelude']).each do |mod|
    next unless compiler.has_module?(mod)

    exported = compiler.exports(mod)
    by_parent = exported.to_h { |p, ex, cs| [p, [ex, cs]] }
    plain = Set.new
    exported.each do |p, ex, cs|
      plain << p if ex && cs.empty?
      cs.each { |c| plain << c unless ex }
    end
    prelude.each do |parent, _ex, children|
      pk = occ(parent)
      if by_parent[parent] && by_parent[parent][0]
        provided[[pk, nil]][mod] = :parent
        children.each do |c|
          provided[[pk, occ(c)]][mod] = :child if by_parent[parent][1].include?(c)
        end
      end
      children.each do |c|
        provided[[pk, occ(c)]][mod] ||= :plain if plain.include?(c)
      end
      # A plain Prelude export (a function) provided plainly by the home.
      provided[[pk, nil]][mod] ||= :plain if children.empty? && plain.include?(parent)
    end
  end
  [order, provided]
end

main = Compiler.new(opts[:ghc])
order, provided = homes_for(main, HOMES)
dropped = []
if opts[:also]
  also = Compiler.new(opts[:also])
  _order2, provided2 = homes_for(also, HOMES)
  missing_mods = HOMES.reject { |m| also.has_module?(m) }
  dropped.concat(missing_mods.map { |m| "#{m} (not in the base of GHC #{also.version})" })
  provided.each do |key, mods|
    mods.each_key do |mod|
      next if mod == 'Prelude'
      next if provided2[key][mod] == mods[mod]

      mods.delete(mod)
      next if missing_mods.include?(mod)

      dropped << "#{mod} for #{key.compact.join('.')} (not exported the same way by GHC #{also.version})"
    end
  end
end

lines = []
lines << '# Generated by prelude-imports/homes.rb; do not edit. Columns: parent,'
lines << '# child (empty for the parent itself), homes in priority order (:plain when'
lines << '# the home exports the child without its parent). Prelude is always last.'
lines << "# Compiler: GHC #{main.version} (#{main.ghc})"
lines << "# Agreeing compiler: GHC #{also.version} (#{also.ghc})" if also
lines << "# Priority: #{HOMES.join(' ')}"
lines << "# Reexports Prelude: #{REEXPORTERS.join(' ')}"
dropped.uniq.each { |d| lines << "# Dropped: #{d}" }
TYPE_OPERATORS.each { |t| lines << "# Type operator: #{t}" }
order.each do |key|
  mods = provided[key]
  ordered = (HOMES + ['Prelude']).select { |m| mods.key?(m) }
  cols = ordered.map { |m| mods[m] == :plain ? "#{m}:plain" : m }
  lines << [key[0], key[1] || '', cols.join(' ')].join("\t")
end
File.write(opts[:out], lines.join("\n") + "\n")
puts "homes.rb: #{order.size} entities, #{order.count { |k| k[1].nil? }} parents, written to #{opts[:out]}"
summary = Hash.new(0)
order.each do |key|
  first = (HOMES + ['Prelude']).find { |m| provided[key].key?(m) }
  summary[first] += 1
end
(HOMES + ['Prelude']).each { |m| printf("  %-20s %3d\n", m, summary[m]) if summary[m].positive? }
puts "  dropped: #{dropped.uniq.size}" unless dropped.empty?
