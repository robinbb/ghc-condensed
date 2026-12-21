#!/usr/bin/env ruby
# frozen_string_literal: true
# Dead-code pass 1 (TODO.md, "Dead code"): the leftovers of the fork's
# removals, found by text alone.
#
# Candidates are the identifiers on the lines the fork's commits deleted
# from compiler/ and ghc/ whose definitions remain at HEAD. A candidate's
# references are its whole-word occurrences outside comments, strings,
# pragmas, export lists, import declarations and its own definition sites.
# A candidate referenced only from inside dead definitions is dead too, and
# the names a dead definition mentions become candidates in turn (the
# fixpoint follows deletions transitively).
#
# Classes: (a) no reference in the live roots or the test roots; (b) no
# reference in the live roots, some in the test roots (the testsuite does
# not keep code alive). Text can only over-count uses (name clashes, a
# constructor matched but never built), so a finding is a candidate whose
# deletion the build then confirms.
#
# Usage: ruby tools/dead/leftovers.rb [FORK_POINT] > report
# Writes _build-work/dead/leftovers.tsv.
require 'fileutils'
require 'set'

ROOT = File.expand_path('../..', __dir__)
Dir.chdir(ROOT)
FORK = ARGV[0] || '3d326d7d28'
OUT = File.join(ROOT, '_build-work', 'dead')
FileUtils.mkdir_p(OUT)

SRC_EXT = /\.(hs|hs-boot|lhs|y|x|hsc)\z/
SCOPE = %w[compiler ghc].freeze
LIVE_ROOTS = %w[compiler ghc libraries utils/haddock/haddock-api
                utils/haddock/haddock-library external-packages/weeder
                external-packages/hie-bios external-packages/doctest
                external-packages/vendored/ghc-tags-core].freeze
TEST_ROOTS = %w[testsuite utils/check-exact utils/check-ppr utils/count-deps
                utils/dump-decls utils/haddock/html-test utils/haddock/latex-test
                utils/haddock/hoogle-test utils/haddock/hypsrc-test
                utils/haddock/haddock-test utils/haddock/haddock-api/test].freeze
# Diagnostic codes name constructors in type-level strings by design.
SKIP_REF_FILES = Set['compiler/GHC/Types/Error/Codes.hs'].freeze

KEYWORDS = Set.new(%w[case class data default deriving do else foreign if import
  in infix infixl infixr instance let module newtype of then type where forall
  family pattern qualified as hiding role stock anyclass via mdo rec proc
  otherwise True False Nothing Just Left Right IO Int Bool String Maybe Either
  return pure fmap map mapM mapM_ show error undefined id const flip not and or
  fst snd seq])

# --- masking --------------------------------------------------------------

# Blanks comments (nested block comments and pragmas included), string
# literals and character literals, keeping newlines and columns.
def mask(src)
  out = src.dup
  i = 0
  n = src.size
  depth = 0
  while i < n
    c = src[i]
    if depth.positive?
      if src[i, 2] == '{-'
        depth += 1; out[i] = ' '; out[i + 1] = ' '; i += 2; next
      elsif src[i, 2] == '-}'
        depth -= 1; out[i] = ' '; out[i + 1] = ' '; i += 2; next
      end
      out[i] = ' ' unless c == "\n"
      i += 1
      next
    end
    if src[i, 2] == '{-'
      depth = 1; out[i] = ' '; out[i + 1] = ' '; i += 2; next
    end
    if src[i, 2] == '--' && (i.zero? || src[i - 1] !~ /[!#$%&*+.\/<=>?@\\^|~:-]/)
      j = i
      j += 1 while j < n && src[j] == '-'
      if j >= n || src[j] !~ /[!#$%&*+.\/<=>?@\\^|~:]/
        j = src.index("\n", i) || n
        (i...j).each { |k| out[k] = ' ' }
        i = j
        next
      end
    end
    if c == '"'
      j = i + 1
      while j < n && src[j] != '"'
        j += 1 if src[j] == '\\'
        j += 1
      end
      (i..[j, n - 1].min).each { |k| out[k] = ' ' unless src[k] == "\n" }
      i = j + 1
      next
    end
    if c == "'" && (i.zero? || src[i - 1] !~ /[\w']/)
      m = src[i..(i + 12)].match(/\A'(\\[^']+|[^\\'\n])'/)
      if m
        (i...(i + m[0].size)).each { |k| out[k] = ' ' }
        i += m[0].size
        next
      end
    end
    i += 1
  end
  out
end

# Blanks the module header's export list and every import declaration:
# a name listed there is not a use.
def mask_header(m)
  out = m.dup
  if (hm = out.match(/^module\b.*?\bwhere\b/m))
    (hm.begin(0)...hm.end(0)).each { |k| out[k] = ' ' unless out[k] == "\n" }
  end
  lines = out.lines
  in_import = false
  lines.map! do |l|
    if l =~ /\Aimport\b/
      in_import = true
      l.gsub(/[^\n]/, ' ')
    elsif in_import && l =~ /\A[ \t]+\S/
      l.gsub(/[^\n]/, ' ')
    else
      in_import = false if l =~ /\A\S/
      l
    end
  end
  lines.join
end

IDENT = /(?<![\w'])([A-Za-z_][\w']*)/

def tokens(text)
  text.scan(IDENT).flatten
end

# --- files ----------------------------------------------------------------

def files_under(roots)
  roots.flat_map do |r|
    next [] unless File.exist?(r)
    `git ls-files -- #{r}`.lines.map(&:chomp).select { |f| f =~ SRC_EXT && File.file?(f) }
  end.uniq
end

scope_files = files_under(SCOPE)
live_files = files_under(LIVE_ROOTS)
# Hadrian's generated sources (primop tables, platform constants, the
# generated parsers) use compiler names no tracked file mentions.
live_files += Dir.glob('_build-lateccs/stage1/compiler/build/**/*.{hs,hs-incl}')
test_files = files_under(TEST_ROOTS) - live_files

masked = {}
read = lambda do |f|
  masked[f] ||= begin
    s = File.binread(f).force_encoding('UTF-8').scrub
    # happy and alex sources hold `'{-#'` tokens and regexes that read as
    # comment openers: left unmasked, they can only over-count uses
    f =~ /\.(y|x)\z/ ? s : mask_header(mask(s))
  end
end

# --- definitions at HEAD --------------------------------------------------

Def = Struct.new(:name, :kind, :file, :line, :span) # span: [first, last] lines

defs = Hash.new { |h, k| h[k] = [] }
scope_files.each do |f|
  lines = read.(f).lines
  # top-level spans: a col-0 identifier starts a group that runs to the next
  # col-0 line naming another binder
  starts = []
  lines.each_with_index do |l, i|
    case l
    when /\A(data|newtype)\s+(?:family\s+|instance\s+)?(?:.*=>\s*)?([A-Z][\w']*)/
      starts << [i, $2, $1 == 'data' || $1 == 'newtype' ? 'type' : 'type'] unless l =~ /\A\w+\s+instance/
      starts << [i, nil, nil] if l =~ /\A\w+\s+instance/
    when /\Atype\s+(?:family\s+)?(?:.*=>\s*)?([A-Z][\w']*)/
      starts << [i, $1, 'type'] unless l =~ /\Atype\s+instance/
    when /\Aclass\s+(?:.*=>\s*)?([A-Z][\w']*)/
      starts << [i, $1, 'class']
    when /\Apattern\s+([A-Z][\w']*)/
      starts << [i, $1, 'pattern']
    when /\A([a-z_][\w']*)\s*(?:,\s*[a-z_][\w']*\s*)*::/
      l.sub(/::.*/m, '').scan(/[a-z_][\w']*/).each { |nm| starts << [i, nm, 'value'] }
    when /\A([a-z_][\w']*)\b[^\n]*?(?<![=<>\/:!])=(?![=>])/
      starts << [i, $1, 'value'] unless KEYWORDS.include?($1)
    when /\A\S/
      starts << [i, nil, nil]
    end
  end
  # merge consecutive groups of the same name into one span
  groups = []
  starts.each do |i, nm, kind|
    if groups.last && nm && groups.last[1] == nm
      next
    end
    groups << [i, nm, kind]
  end
  groups.each_with_index do |(i, nm, kind), gi|
    next unless nm
    last = (groups[gi + 1] ? groups[gi + 1][0] : lines.size) - 1
    last -= 1 while last > i && lines[last].strip.empty?
    defs[nm] << Def.new(nm, kind, f, i + 1, [i + 1, last + 1])
    if %w[type class].include?(kind)
      body = lines[i..last]
      body.each_with_index do |bl, k|
        ln = i + k + 1
        if k.zero? && bl =~ /=\s*([A-Z][\w']*)/ && kind == 'type'
          defs[$1] << Def.new($1, 'constructor', f, ln, [ln, ln])
        end
        next if k.zero?
        if bl =~ /\A\s+[=|]\s*(?:forall[^.]*\.\s*)?(?:[^=]*=>\s*)?([A-Z][\w']*)/
          defs[$1] << Def.new($1, 'constructor', f, ln, [ln, ln])
        elsif bl =~ /\A\s+([A-Z][\w']*)\s*(?:,\s*[A-Z][\w']*\s*)*::/ && kind == 'type'
          bl.sub(/::.*/m, '').scan(/[A-Z][\w']*/).each { |c| defs[c] << Def.new(c, 'constructor', f, ln, [ln, ln]) }
        end
        if bl =~ /\A\s+[{,]?\s*([a-z_][\w']*)\s*(?:,\s*[a-z_][\w']*\s*)*::/
          kd = kind == 'class' ? 'method' : 'field'
          bl.sub(/::.*/m, '').scan(/[a-z_][\w']*/).each { |c| defs[c] << Def.new(c, kd, f, ln, [ln, ln]) }
        end
      end
    end
  end
end

# --- candidates from the fork's deleted lines -----------------------------

deleted_by = Hash.new { |h, k| h[k] = Set.new }
commits = `git rev-list --reverse #{FORK}..HEAD -- #{SCOPE.join(' ')}`.split
commits.each do |c|
  diff = `git show --format= --unified=0 #{c} -- #{SCOPE.join(' ')}`
  file = nil
  diff.each_line do |l|
    if l.start_with?('+++ ')
      file = l[6..].to_s.strip
    elsif l.start_with?('-') && !l.start_with?('---') && file =~ SRC_EXT
      text = file =~ /\.(y|x)\z/ ? l[1..] : mask(l[1..])
      tokens(text).each { |t| deleted_by[t] << c[0, 10] }
    end
  end
end

# --- references -----------------------------------------------------------

# occurrences: name -> [[file, line], ...] in a root set
def occurrences(files, names, read)
  occ = Hash.new { |h, k| h[k] = [] }
  files.each do |f|
    next if SKIP_REF_FILES.include?(f)
    read.(f).each_line.with_index do |l, i|
      l.scan(IDENT) { |(t)| occ[t] << [f, i + 1] if names.include?(t) }
    end
  end
  occ
end

defined = defs.keys.to_set
# The GHC API's documented face is a root (the user, 2026-12-20): every name
# the GHC module exports, through `module M` re-exports too (all of M's
# exports, or all its top-level definitions when it has no export list),
# and a `T(..)` item's constructors and fields (the definitions inside T's
# declaration). What those definitions use stays live because their files
# are live roots.
def module_file(m)
  base = File.join('compiler', m.tr('.', '/'))
  ["#{base}.hs", "#{base}.lhs"].find { |f| File.file?(f) }
end

def export_items(file)
  text = mask(File.read(file))
  head = text[/^module\s+[\w.]+\s*(\((.*?)\))?\s*where/m] or return nil
  body = head[/\((.*)\)\s*where\z/m, 1] or return nil
  items = []
  depth = 0
  cur = +''
  body.each_char do |c|
    depth += 1 if c == '('
    depth -= 1 if c == ')'
    if c == ',' && depth.zero?
      items << cur.strip
      cur = +''
    else
      cur << c
    end
  end
  items << cur.strip
  items.reject(&:empty?)
end

def exports_of(m, defs, seen = Set.new)
  return Set.new if seen.include?(m)
  seen << m
  file = module_file(m) or return Set.new
  items = export_items(file)
  if items.nil?
    return defs.select { |_, ds| ds.any? { |d| d.file == file } }.keys.to_set
  end
  out = Set.new
  items.each do |it|
    if (mm = it[/\Amodule\s+([\w.]+)\z/, 1])
      out |= exports_of(mm, defs, seen)
    elsif (t = it[/\A(?:type\s+|data\s+|pattern\s+)?\(?([^\s(),]+)\)?\s*\(\s*\.\.\s*\)\z/, 1])
      out << t
      defs[t].select { |d| %w[type class].include?(d.kind) }.each do |td|
        defs.each do |n, ds|
          out << n if ds.any? { |d| d.file == td.file && d.line >= td.span[0] && d.line <= td.span[1] && d != td }
        end
      end
    else
      it.scan(/[A-Za-z_][\w']*|\([^)\s]+\)/).each { |x| out << x.delete('()') }
    end
  end
  out
end

GHC_ROOTS = exports_of('GHC', defs)
warn "GHC module roots: #{GHC_ROOTS.size} names"
cands = deleted_by.keys.select { |n| defined.include?(n) && !KEYWORDS.include?(n) && n.size > 1 && !GHC_ROOTS.include?(n) }.to_set

live_occ = occurrences(live_files, defined, read)
test_occ = occurrences(test_files, defined, read)

def in_span?(d, f, ln)
  d.file == f && ln >= d.span[0] && ln <= d.span[1]
end

# The fixpoint, run twice: with the test roots keeping names alive (class
# (a)), then without (classes (a) and (b)). A name only a class (b)
# definition uses is itself class (b).
fixpoint = lambda do |tests_keep_alive|
  dead = Set.new
  dead_spans = Hash.new { |h, k| h[k] = [] } # file -> [[first, last], ...]
  cs = cands.dup
  loop do
    changed = false
    cs.to_a.sort.each do |n|
      next if dead.include?(n)
      ds = defs[n]
      live = live_occ[n].reject do |f, ln|
        ds.any? { |d| in_span?(d, f, ln) } ||
          dead_spans[f].any? { |a, b| ln >= a && ln <= b }
      end
      next unless live.empty?
      next if tests_keep_alive && !test_occ[n].empty?
      dead << n
      changed = true
      ds.each do |d|
        next unless %w[value type class pattern].include?(d.kind)
        dead_spans[d.file] << d.span
        # names this definition mentions become candidates
        File.readlines(d.file)[(d.span[0] - 1)..(d.span[1] - 1)].to_a.each do |l|
          tokens(mask(l)).each { |t| cs << t if defined.include?(t) && !KEYWORDS.include?(t) && t.size > 1 && !GHC_ROOTS.include?(t) }
        end
      end
    end
    break unless changed
  end
  dead
end
dead_a = fixpoint.(true)
dead_ab = fixpoint.(false)
dead = {}
dead_ab.each { |n| dead[n] = dead_a.include?(n) ? 'a' : 'b' }

# --- report ---------------------------------------------------------------

rows = dead.keys.sort.flat_map do |n|
  defs[n].map do |d|
    lines = d.span[1] - d.span[0] + 1
    [dead[n], d.kind, n, "#{d.file}:#{d.line}", lines,
     deleted_by.key?(n) ? deleted_by[n].to_a.join(',') : '(transitive)',
     test_occ[n].first(3).map { |f, l| "#{f}:#{l}" }.join(' ')]
  end
end
File.write(File.join(OUT, 'leftovers.tsv'), rows.map { |r| r.join("\t") }.join("\n") + "\n")

puts "commits scanned: #{commits.size}; names on deleted lines: #{deleted_by.size}; " \
     "still defined: #{deleted_by.keys.count { |n| defined.include?(n) }}"
%w[a b].each do |cls|
  rs = rows.select { |r| r[0] == cls }
  puts "class (#{cls}): #{rs.map { |r| r[2] }.uniq.size} names, #{rs.sum { |r| r[4] }} lines, " \
       "#{rs.map { |r| r[3].split(':').first }.uniq.size} files"
  rs.group_by { |r| r[1] }.sort.each { |k, v| puts "  #{k}: #{v.size}" }
end
