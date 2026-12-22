#!/usr/bin/env ruby
# frozen_string_literal: true
# Dead-code pass 3 (TODO.md, "Dead code"): the data constructors that are
# matched but never built.
#
# A constructor no expression builds has no value at run time, so every
# pattern on it is a dead branch. tools/dead/HieUses.hs dumps the
# occurrences of every Name in the HIE files tools/dead/hie.rb writes,
# each with its role (pattern, expression, type); this script reads the
# dump and lists each constructor whose occurrences are patterns only (an
# occurrence in an expression, a type, a pattern synonym or a pragma
# counts as a use). Reachability is pass 2's: weeder over the same HIE
# files left no unreachable declaration but its class (b), the
# declarations only the test roots use, whose occurrences count for
# nothing here.
#
# Builders outside the source count as uses: pass 2's root modules (GHC
# and the plugin API) export a constructor to programs that may build it;
# a derived Read, Enum or Ix instance builds every constructor of its
# type, a derived Bounded the first and the last (the derived code is
# generated and its HIE nodes name no constructor, so the deriving clauses
# decide). A derived Data or Generic instance builds only through
# `gunfold`, `fromConstr` or `to`, and the compiler calls just
# `fromConstr`, for Role (measured from the HIE files, 2026-12-21; the
# user's choice to count only that). Every derived instance but a builder
# reads the fields, so a field it reads is kept. A
# newtype's constructor is listed apart, since `coerce` and newtype
# deriving build it without naming it. A Binary instance's `get` builds
# what it decodes in the source, so it needs no rule.
#
# A text check stands beside the HIE files, as in weed.rb: a constructor
# named in a live root outside them (haddock-api, the corpus packages that
# link ghc) or on a line of compiler/ or ghc/ inside a CPP conditional is
# kept, and one named only in the test roots is class (b).
#
# Usage: ruby tools/dead/garbage.rb [USES.tsv]
# Writes _build-work/dead/garbage.tsv and prints the report.
require 'set'
require_relative 'text'

ROOT = File.expand_path('../..', __dir__)
Dir.chdir(ROOT)
OUT = File.join(ROOT, '_build-work', 'dead')
USES = ARGV[0] || File.join(OUT, 'uses.tsv')

SRC_EXT = /\.(hs|hs-boot|lhs|y|x|hsc)\z/
LIVE_ROOTS = %w[utils/haddock/haddock-api utils/haddock/driver
                external-packages/weeder external-packages/hie-bios
                external-packages/doctest
                external-packages/vendored/ghc-tags-core].freeze
TEST_ROOTS = %w[testsuite utils/check-exact utils/check-ppr utils/count-deps
                utils/dump-decls linters/lint-codes].freeze
GENERATED = %r{\A_build-lateccs/}
BUILDERS = %w[GHC.Internal.Read.Read GHC.Internal.Enum.Enum GHC.Internal.Ix.Ix].freeze
DATA = 'GHC.Internal.Data.Data.Data'
# the types whose Data instance builds values (`fromConstr`), measured
DATA_BUILT = %w[Language.Haskell.Syntax.Basic.Role].freeze
BOUNDED = 'GHC.Internal.Enum.Bounded'
# pass 2's roots: a program using the GHC API may build what they export
ROOT_MODULES = %w[GHC GHC.Plugins GHC.Tc.Plugin GHC.Driver.Plugins].freeze
# the hooks a plugin raises its own diagnostics through, outside those
# modules' exports: kept as API (the user, 2026-12-21)
API_HOOKS = %w[GHC.Tc.Errors.Types.TcRnUnknownMessage GHC.HsToCore.Errors.Types.DsUnknownMessage
               GHC.Driver.Errors.Types.GhcUnknownMessage GHCi.UI.Exception.GhciUnknownMessage].freeze

Con = Struct.new(:name, :type, :file, :line, :col, :top, :builds, :pats, :why, :test_builds) do
  def occ = name.split('.').last
end

def files_under(roots)
  roots.flat_map do |r|
    next [] unless File.exist?(r)
    `git ls-files -- #{r}`.lines.map(&:chomp).select { |f| f =~ SRC_EXT && File.file?(f) }
  end.uniq
end

# --- the dump -------------------------------------------------------------

cons = {}
derived = Hash.new { |h, k| h[k] = Set.new } # type -> classes
standalone = []
api = Set.new
exporters = Hash.new { |h, k| h[k] = Set.new } # name -> modules exporting it
occs = []
field_occs = []
conpats = []
local_bind = {} # "file:L:C:occ" -> key of a local Name bound there
local_used = Set.new
File.foreach(USES) do |l|
  r = l.chomp.split("\t", -1)
  case r[0]
  when 'con'
    cons[r[5]] ||= Con.new(r[5], r[4], r[1], r[2].to_i, r[3].to_i, nil, [], [], nil, [])
  when 'deriv' then r[4].split(',').each { |c| derived[r[3]] << c }
  when 'sderiv' then standalone << r[3].split(',')
  when 'export'
    r[3..].each { |n| exporters[n] << r[2] }
    r[3..].each { |n| api << n } if ROOT_MODULES.include?(r[2])
  when 'conpat' then conpats << r
  when 'occ'
    if r[4] == 'd' then occs << r
    elsif r[7].include?('field:') then field_occs << r
    elsif r[2].empty?
      ctxs = r[7].split(',')
      local_bind["#{r[1]}:#{r[5]}:#{r[6]}:#{r[3]}"] = r[11] if ctxs.include?('bind')
      local_used << r[11] if ctxs.include?('use')
    end
  end
end
standalone.each do |names|
  cls = names & (BUILDERS + [BOUNDED, DATA])
  (names - cls).each { |t| cls.each { |c| derived[t] << c } }
end

# class (b) declarations of pass 2: file -> start lines
class_b = Hash.new { |h, k| h[k] = Set.new }
weed_tsv = File.join(OUT, 'weed.tsv')
if File.exist?(weed_tsv)
  File.foreach(weed_tsv) do |l|
    c, _, _, _, loc = l.chomp.split("\t")
    next unless c == 'b'
    f, ln = loc.split(':')
    class_b[f] << ln.to_i
  end
end
in_class_b = ->(file, top) { (a, b = top.split('-').map(&:to_i)) && class_b[file].any? { |x| x >= a && x <= b } }

occs.each do |_, src, mod, occ, _, line, col, ctx, role, top, flags, _|
  c = cons["#{mod}.#{occ}"] or next
  ctxs = ctx.split(',')
  if ctxs.include?('decl:con')
    c.top = top if c.file == src && c.line == line.to_i
    next
  end
  next if ctxs.all? { |x| x.start_with?('ie:') }
  site = [src, line.to_i, col.to_i]
  if in_class_b.(src, top)
    c.test_builds << site unless role == 'pat'
    next
  end
  if role == 'pat' && !flags.split.include?('patsyn')
    c.pats << site
  else
    c.builds << site
  end
end

# --- builders outside the source -------------------------------------------

by_type = cons.values.group_by(&:type)
by_type.each_value { |cs| cs.sort_by! { |c| [c.file, c.line, c.col] } }
source = Hash.new { |h, f| h[f] = File.binread(f).force_encoding('UTF-8').scrub.lines }
newtype = lambda do |c|
  a = c.top.to_s.split('-').first.to_i
  a = c.line if a.zero?
  mask(source[c.file][(a - 1)...c.line].join) =~ /\bnewtype\b/
end

unbuilt = cons.values.select { |c| c.builds.empty? }
unbuilt.each do |c|
  cls = derived[c.type]
  if api.include?(c.name) || API_HOOKS.include?(c.name)
    c.why = 'api'
  elsif (b = (cls & BUILDERS) + (DATA_BUILT.include?(c.type) ? cls & [DATA] : [])).any?
    c.why = "derived #{b.map { |x| x.split('.').last }.join(', ')}"
  elsif cls.include?(BOUNDED) && [by_type[c.type].first, by_type[c.type].last].include?(c)
    c.why = 'derived Bounded'
  elsif newtype.(c)
    c.why = 'newtype'
  end
end


# --- record fields never read ----------------------------------------------

Field = Struct.new(:name, :file, :line, :col, :cons, :reads, :test_reads, :writes, :why) do
  def occ = name.split('.').last
end

# The constructors and fields of each declaration in source order give
# each field its position in each constructor that has it.
decls = Hash.new { |h, k| h[k] = [] }
fields = {}
occs.each do |_, src, mod, occ, _, line, col, ctx, _, top, *|
  decls["#{src}:#{top}"] << [line.to_i, col.to_i, :con, "#{mod}.#{occ}"] if ctx.split(',').include?('decl:con')
end
field_occs.each do |_, src, mod, occ, _, line, col, ctx, _, top, *|
  next unless ctx.split(',').include?('field:decl')
  name = "#{mod}.#{occ}"
  decls["#{src}:#{top}"] << [line.to_i, col.to_i, :field, name]
  fields[name] ||= Field.new(name, src, line.to_i, col.to_i, [], [], [], [], nil)
end
positions = Hash.new { |h, k| h[k] = [] }
decls.each_value do |items|
  con = nil
  items.uniq.sort.each do |_, _, kind, name|
    if kind == :con then con = name
    elsif con
      positions[con] << name unless positions[con].include?(name)
      fields[name].cons << con unless fields[name].cons.include?(con)
    end
  end
end

rec_items = {} # "file:L:C:field" -> the shape of the pattern binding it
pos_pats = Hash.new { |h, k| h[k] = [] }
conpats.each do |_, src, line, _, con, form, args, top|
  if form == 'record'
    args.split(';').each do |it|
      rec_items["#{src}:#{$2}:#{$3}:#{$1}"] = $4 if it =~ /\A(.+)@(\d+):(\d+)=(.+)\z/
    end
  else
    pos_pats[con] << [src, line.to_i, args.split(';'), top]
  end
end

read_by = ->(f, src, top) { in_class_b.(src, top) ? f.test_reads : f.reads }
field_occs.each do |_, src, mod, occ, _, line, col, ctx, _, top, *|
  f = fields["#{mod}.#{occ}"] or next
  ctxs = ctx.split(',')
  site = [src, line.to_i]
  if ctxs.include?('field:occ') || ctxs.include?('use')
    read_by.(f, src, top) << site
  elsif ctxs.include?('field:assign')
    f.writes << site
  elsif ctxs.include?('field:match')
    # an explicit pattern reads the field unless it is a wildcard; a pun or
    # a `..` binds a variable named like the field, read if that is used
    read = case rec_items["#{src}:#{line}:#{col}:#{f.name}"]
           when 'var', 'other' then true
           when 'wild', 'uvar' then false
           else
             k = local_bind["#{src}:#{line}:#{col}:#{occ}"]
             k.nil? || local_used.include?(k)
           end
    read_by.(f, src, top) << site if read
  end
end
# a positional pattern reads the fields at its non-wildcard positions
fields.each_value do |f|
  f.cons.each do |c|
    k = positions[c].index(f.name)
    pos_pats[c].each do |src, line, kinds, top|
      read_by.(f, src, top) << [src, line] if %w[var other].include?(kinds[k])
    end
  end
end

NOT_READERS = BUILDERS + [BOUNDED]
unread = fields.values.select { |f| f.reads.empty? }
unread.each do |f|
  types = f.cons.map { |c| cons[c]&.type }.compact.uniq
  readers = types.flat_map { |t| derived[t].to_a } - NOT_READERS
  if api.include?(f.name) then f.why = 'api'
  elsif readers.any? then f.why = "derived #{readers.uniq.map { |x| x.split('.').last }.sort.join(', ')}"
  end
end

# --- the text check --------------------------------------------------------

IMPORT = /^import\s+(?:\{-#\s*SOURCE\s*#-\}\s*)?(?:safe\s+)?(?:qualified\s+)?(?:"[^"]*"\s+)?([A-Z][\w.]*)/
imports = Hash.new { |h, f| h[f] = File.binread(f).force_encoding('UTF-8').scrub.scan(IMPORT).flatten.to_set }
masked = Hash.new { |h, f| h[f] = mask_header(mask(File.binread(f).force_encoding('UTF-8').scrub)) }

# The first place each item is named outside its own declaration, in a
# file that defines it or imports a module exporting it (`LT` in a
# corpus file is Ordering's): name -> [file, line].
def text_uses(files, items, masked, imports, exporters, only = nil)
  by_occ = items.group_by(&:occ)
  found = {}
  idents, ops = by_occ.keys.partition { |n| n =~ /\A[A-Za-z_][\w']*\z/ }
  idents = idents.to_set
  op_res = ops.map { |n| [n, /(?<![!#$%&*+.\/<=>?@\\^|~:-])#{Regexp.escape(n)}(?![!#$%&*+.\/<=>?@\\^|~:-])/] }
  files.each do |f|
    keep = only&.call(f)
    next if keep&.empty?
    masked[f].each_line.with_index do |l, i|
      next if keep && !keep.include?(i + 1)
      hits = l.scan(/(?<![\w'])([A-Za-z_][\w']*)(?![\w'])/).flatten.select { |t| idents.include?(t) }
      hits += op_res.filter_map { |n, re| n if l =~ re }
      hits.uniq.each do |o|
        by_occ[o].each do |it|
          next if found[it.name] || (it.file == f && it.line == i + 1)
          next unless it.file == f || imports[f].intersect?(exporters[it.name])
          found[it.name] = [f, i + 1]
        end
      end
    end
  end
  found
end

cpp_lines = lambda do |f|
  depth = 0
  set = Set.new
  File.binread(f).force_encoding('UTF-8').scrub.each_line.with_index do |l, i|
    if l =~ /\A\s*#\s*if/ then depth += 1
    elsif l =~ /\A\s*#\s*endif/ then depth -= 1 if depth.positive?
    elsif depth.positive? then set << i + 1
    end
  end
  set
end

candidates = unbuilt.reject(&:why) + unread.reject(&:why)
live = text_uses(files_under(LIVE_ROOTS), candidates, masked, imports, exporters)
cpp = text_uses(files_under(%w[compiler ghc]), candidates, masked, imports, exporters, cpp_lines)
test = text_uses(files_under(TEST_ROOTS), candidates, masked, imports, exporters)
candidates.each do |c|
  if (u = live[c.name]) then c.why = "use: #{u.join(':')}"
  elsif (u = cpp[c.name]) then c.why = "cpp: #{u.join(':')}"
  end
end

# --- report ----------------------------------------------------------------

classify = lambda do |x, test_sites|
  cls = if x.why then 'kept'
        elsif test[x.name] || test_sites.any? then 'b'
        else 'a'
        end
  gen = x.file =~ GENERATED || !source[x.file][x.line - 1].to_s.include?(x.occ) ? 'generated' : 'source'
  why = x.why || (cls == 'b' ? "test: #{(test[x.name] || test_sites.first.first(2)).join(':')}" : '')
  [cls, gen, why]
end
con_rows = unbuilt.map { |c| [*classify.(c, c.test_builds), c] }
field_rows = unread.map { |f| [*classify.(f, f.test_reads), f] }
File.open(File.join(OUT, 'garbage.tsv'), 'w') do |io|
  con_rows.sort_by { |cl, g, _, c| [cl, g, c.file, c.line] }.each do |cl, g, why, c|
    io.puts ['con', cl, g, c.type, c.name, "#{c.file}:#{c.line}", "#{c.pats.size} patterns", why].join("\t")
  end
  field_rows.sort_by { |cl, g, _, f| [cl, g, f.file, f.line] }.each do |cl, g, why, f|
    io.puts ['field', cl, g, f.cons.join(','), f.name, "#{f.file}:#{f.line}", "#{f.writes.size} writes", why].join("\t")
  end
end

summary = lambda do |title, total, rows, uses|
  puts "#{title}: #{total}, #{rows.size} #{uses}"
  rows.group_by(&:first).sort.each do |cl, rs|
    src = rs.select { |_, g, _, _| g == 'source' }
    puts "  #{cl}: #{rs.size} (#{src.size} in sources, in #{src.map { |*, x| x.file }.uniq.size} files)"
    next unless cl == 'kept'
    rs.map { |_, _, why, _| why[/\A[^:]+/].sub(/\Aderived .*/, 'derived') }.tally.sort.each do |w, n|
      puts "    #{w}: #{n}"
    end
  end
end
summary.('constructors', cons.size, con_rows, 'built nowhere')
summary.('record fields', fields.size, field_rows, 'read nowhere')
