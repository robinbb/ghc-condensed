#!/usr/bin/env ruby
# frozen_string_literal: true
# Dead-code pass 3: deletes the constructors and record fields that
# tools/dead/garbage.rb lists as class (a), from the spans the HIE dump
# (tools/dead/HieUses.hs) records.
#
# A constructor goes with its declaration and its doc comments, every
# clause that matches on it (an equation or a case or \case alternative:
# such a clause can never match), its items in export and import lists,
# and the diagnostic code of a diagnostic, which becomes `Outdated`. A
# field goes with its declaration and doc comments, its items in record
# constructions, updates and patterns, and its export items.
#
# Items of a list (constructors between `=` and `|`, fields between `{` and
# `,`, export items between `(` and `,`) are deleted by line when they have
# lines of their own: the item's lines with the comments attached to it
# (a `-- |` block or same-indented comment lines directly above, `-- ^` or
# deeper-indented comment lines directly below); when the first item goes,
# the next surviving item takes over the opening `=`, `{` or `(`, and when
# the last item of a trailing-comma list goes, the item before it loses
# its comma. An item sharing its line goes with the separator beside it
# and the blanks around that.
#
# The rest is listed for a hand edit: a clause sharing its lines, a guard,
# a positional pattern or construction of a constructor that loses a
# field, an update whose only item is the field, a list left empty.
#
# Usage: ruby tools/dead/garbage-delete.rb [CONS] [FIELDS]
# CONS and FIELDS hold one qualified name per line (default:
# _build-work/dead/targets.txt and field-targets.txt).
require 'set'
require_relative 'text'

ROOT = File.expand_path('../..', __dir__)
Dir.chdir(ROOT)
OUT = File.join(ROOT, '_build-work', 'dead')
cons = File.readlines(ARGV[0] || File.join(OUT, 'targets.txt')).map(&:chomp).reject(&:empty?).to_set
fields = File.readlines(ARGV[1] || File.join(OUT, 'field-targets.txt')).map(&:chomp).reject(&:empty?).to_set
occ_of = ->(q) { q[/(?:[A-Z][\w']*\.)*(.+)\z/, 1] }

text = Hash.new { |h, f| h[f] = File.read(f, encoding: 'UTF-8') }
masked = Hash.new { |h, f| h[f] = mask(text[f]) }
lines = Hash.new { |h, f| h[f] = text[f].lines }
mlines = Hash.new { |h, f| h[f] = masked[f].lines }
line_starts = Hash.new do |h, f|
  starts = [0]
  text[f].each_char.with_index { |c, i| starts << i + 1 if c == "\n" }
  h[f] = starts
end
off = ->(f, l, c) { line_starts[f][l - 1] + c - 1 }
line_at = ->(f, i) { line_starts[f].bsearch_index { |s| s > i }&.then { |k| k } || line_starts[f].size }
parse_span = lambda do |s|
  a, b = s.split('-')
  a.split(':').map(&:to_i) + b.split(':').map(&:to_i)
end

del_line_set = Hash.new { |h, k| h[k] = Set.new } # file -> 1-based lines to delete
dels = Hash.new { |h, k| h[k] = [] }               # file -> [[from, to)] within lines
subs = Hash.new { |h, k| h[k] = [] }               # file -> [[pos, char]] replacements
hand = []
outdated = []

comment_line = ->(s) { s.to_s =~ /\A\s*--/ }
indent = ->(s) { s.to_s[/\A[ \t]*/].size }
code_blank = ->(f, l) { mlines[f][l - 1].to_s.strip.empty? }

# The lines a declaration item at l1..l2 owns with its comments.
owned = lambda do |f, l1, l2|
  a = l1
  ind = indent.(lines[f][l1 - 1])
  a -= 1 while a > 1 && comment_line.(lines[f][a - 2]) &&
                (indent.(lines[f][a - 2]) == ind || lines[f][a - 2] =~ /\A\s*-- \|/)
  # an `-- |` block above belongs to the item, plain comments only if they
  # sit at its indentation, and so does a block comment ending right above
  if a > 1 && lines[f][a - 2].rstrip.end_with?('-}') && mlines[f][a - 2].strip.empty?
    k = a - 1
    k -= 1 while k > 1 && lines[f][k - 1] !~ /\{-/
    a = k if lines[f][k - 1] =~ /\A\s*(\{-|[|,=]\s*\{-)/
  end
  b = l2
  b += 1 while b < lines[f].size && comment_line.(lines[f][b]) &&
                (lines[f][b] =~ /\A\s*-- \^/ || indent.(lines[f][b]) > ind) &&
                lines[f][b] !~ /\A\s*-- [|*$]/
  [a, b]
end

# Deletes the item s...e of a list with separator `sep` and opener `open`.
# `docs`: the item's comments go with it (declarations). Returns false when
# the item must be edited by hand, true when done, or a follow-up for its
# neighbours.
del_item = lambda do |f, s, e, sep, open, docs|
  m = masked[f]
  # the nearest code before and after the item, across lines and comments
  j = s - 1
  j -= 1 while j >= 0 && m[j] =~ /\s/
  k = e
  k += 1 while k < m.size && m[k] =~ /\s/
  before = j >= 0 ? m[j] : nil
  after = m[k]
  l1 = line_at.(f, s)
  l2 = line_at.(f, e - 1)
  lj = j >= 0 ? line_at.(f, j) : 0
  starts = ->(l, i) { m[line_starts[f][l - 1]...i].strip.empty? }
  ends_line = ->(l, i) { m[i...(line_starts[f][l] || m.size)].strip.empty? }
  post_k = m[e...(line_starts[f][l2] || m.size)].strip
  # the separator (or opener) before the item starts its line: the item
  # owns the lines from there (`| -- | doc` above a constructor)
  lead = [sep, open].include?(before) && starts.(lj, j)
  if (lead || starts.(l1, s)) && (post_k.empty? || post_k == sep)
    first = lead ? lj : l1
    a, b = docs ? owned.(f, first, l2) : [first, l2]
    (a..b).each { |l| del_line_set[f] << l }
    return [:promote, f, b, sep, open, l1] if lead && before == open
    return true if lead || post_k == sep
    # trailing separators: the last item takes its previous's separator,
    # unless the item was the first, after an opener ending its line
    return false if before == open
    [:unsep, f, a, sep, l1]
  elsif before == sep
    start = j
    start -= 1 while start.positive? && m[start - 1] =~ /[ \t]/
    dels[f] << [start, e]
    true
  elsif after == sep
    k2 = k + 1
    k2 += 1 while m[k2] =~ /[ \t]/
    dels[f] << [s, k2]
    true
  else
    false
  end
end
followups = []

# --- constructors --------------------------------------------------------

rows = []
File.foreach(File.join(OUT, 'uses.tsv')) { |l| rows << l.chomp.split("\t", -1) }

rows.each do |r|
  next unless r[0] == 'condecl' && (r[3].split(',') & cons.to_a).any?
  f = r[1]
  l1, c1, l2, c2 = parse_span.(r[2])
  s = off.(f, l1, c1)
  e = off.(f, l2, c2)
  if text[f][s...e] =~ /\A[\w', ]+::/ # GADT style: whole lines
    if masked[f].lines[l1 - 1][0...c1 - 1].strip.empty? && mlines[f][l2 - 1][c2 - 1..].to_s.strip.empty?
      a, b = owned.(f, l1, l2)
      (a..b).each { |l| del_line_set[f] << l }
    else
      hand << [f, l1, "GADT constructor #{r[3]} shares its lines"]
    end
    next
  end
  res = del_item.(f, s, e, '|', '=', true)
  if res == false then hand << [f, l1, "constructor #{r[3]}: no separator beside it"]
  elsif res.is_a?(Array) then followups << (res + [r[3]])
  end
end

clauses = Set.new
rows.each do |r|
  next unless r[0] == 'conpat' && cons.include?(r[4])
  f = r[1]
  kind, span, ctx, flags = r[8], r[9], r[10], r[11]
  l1, c1, l2, c2 = parse_span.(span)
  whole = mlines[f][l1 - 1][0...c1 - 1].strip.empty? && mlines[f][l2 - 1].to_s[c2 - 1..].to_s.strip.empty?
  if kind != 'Match' || !flags.to_s.empty? || !whole
    hand << [f, l1, "#{kind} clause on #{occ_of.(r[4])} (#{ctx}#{whole ? '' : ', shares its lines'}#{flags.to_s.empty? ? '' : ", #{flags}"})"]
    next
  end
  next unless clauses.add?([f, l1, l2])
  # a case alternative's own comment lines above it go too
  a = l1
  a -= 1 while c1 > 1 && a > 1 && comment_line.(lines[f][a - 2]) && indent.(lines[f][a - 2]) == c1 - 1
  (a..l2).each { |l| del_line_set[f] << l }
end

# --- fields ----------------------------------------------------------------

rows.each do |r|
  next unless r[0] == 'fielddecl' && (r[3].split(',') & fields.to_a).any?
  f = r[1]
  l1, c1, l2, c2 = parse_span.(r[2])
  if r[3].split(',').size > 1
    hand << [f, l1, "field declaration #{r[3]} declares several"]
    next
  end
  res = del_item.(f, off.(f, l1, c1), off.(f, l2, c2), ',', '{', true)
  if res == false then hand << [f, l1, "field #{r[3]}: no separator beside it"]
  elsif res.is_a?(Array) then followups << (res + [r[3]])
  end
end

rows.each do |r|
  next unless r[0] == 'fieldbind'
  ns = r[3].split(',')
  next unless (ns & fields.to_a).any? && ns.size == 1 # a `..` needs nothing
  f = r[1]
  l1, c1, l2, c2 = parse_span.(r[2])
  s = off.(f, l1, c1)
  e = off.(f, l2, c2)
  # the only item: a construction keeps `C {}`, an update is a hand edit
  j = s - 1
  j -= 1 while j >= 0 && masked[f][j] =~ /\s/
  k = e
  k += 1 while k < masked[f].size && masked[f][k] =~ /\s/
  if masked[f][j] == '{' && masked[f][k] == '}'
    if masked[f][0...j] =~ /[A-Z][\w']*\s*\z/
      dels[f] << [j + 1, k]
    else
      hand << [f, l1, "#{occ_of.(r[3])} is the only item of a record update"]
    end
    next
  end
  res = del_item.(f, s, e, ',', '{', false)
  if res == false then hand << [f, l1, "field binding #{r[3]}: no separator beside it"]
  elsif res.is_a?(Array) then followups << (res + [r[3]])
  end
end

# A record constructor that loses a field: its positional patterns and
# constructions are edited by hand.
field_cons = Set.new
by_decl = Hash.new { |h, k| h[k] = [] }
rows.each do |r|
  next unless r[0] == 'occ'
  ctx = r[7].split(',')
  by_decl["#{r[1]}:#{r[9]}"] << r if ctx.include?('decl:con') || ctx.include?('field:decl')
end
by_decl.each_value do |items|
  con = nil
  items.sort_by { |x| [x[5].to_i, x[6].to_i] }.each do |x|
    if x[7].split(',').include?('decl:con') then con = "#{x[2]}.#{x[3]}"
    elsif con && fields.include?("#{x[2]}.#{x[3]}") then field_cons << con
    end
  end
end
rows.each do |r|
  if r[0] == 'conpat' && field_cons.include?(r[4]) && r[5] != 'record'
    hand << [r[1], r[2].to_i, "positional pattern of #{occ_of.(r[4])}, which loses a field"]
  elsif r[0] == 'occ' && r[4] == 'd' && r[8] == 'expr' && field_cons.include?("#{r[2]}.#{r[3]}")
    f = r[1]
    i = off.(f, r[5].to_i, r[6].to_i) + r[3].size
    i += 1 while i < masked[f].size && masked[f][i] =~ /\s/
    hand << [f, r[5].to_i, "positional construction of #{r[3]}, which loses a field"] unless masked[f][i] == '{'
  end
end

# --- export and import items ---------------------------------------------

rows.each do |r|
  next unless r[0] == 'occ' && r[7].split(',').all? { |x| x.start_with?('ie:') }
  name = "#{r[2]}.#{r[3]}"
  next unless (r[4] == 'd' && cons.include?(name)) || (r[4] == 'v' && fields.include?(name))
  f = r[1]
  s = off.(f, r[5].to_i, r[6].to_i)
  e = text[f][s] == '(' ? text[f].index(')', s) + 1 : s + r[3].size
  res = del_item.(f, s, e, ',', '(', false)
  next if res == true
  if res.is_a?(Array) then followups << (res + [r[3]])
  else
    j = s - 1
    j -= 1 while j >= 0 && masked[f][j] =~ /\s/
    k = e
    k += 1 while k < masked[f].size && masked[f][k] =~ /\s/
    if masked[f][j] == '(' && masked[f][k] == ')'
      dels[f] << [s, e] # `T(C)` becomes `T()`
    else
      hand << [f, r[5].to_i, "export or import item #{r[3]}"]
    end
  end
end

# --- what a deleted first or last item leaves to its neighbours -------------

followups.each do |kind, f, at, sep, *rest|
  if kind == :promote
    open, l1, name = rest
    # the first line after the item, not deleted, that holds code
    l = at + 1
    l += 1 while l <= lines[f].size && (del_line_set[f].include?(l) || code_blank.(f, l))
    m = mlines[f][l - 1].to_s
    k = m.index(/\S/)
    if k && m[k] == sep
      subs[f] << [line_starts[f][l - 1] + k, open]
    else
      hand << [f, l1, "#{name} was the list's first item and no item follows"]
    end
  else
    l1, name = rest
    # the last line before the item that holds code ends with the separator
    l = at - 1
    l -= 1 while l >= 1 && (del_line_set[f].include?(l) || code_blank.(f, l))
    m = mlines[f][l - 1].to_s.rstrip
    if m.end_with?(sep)
      subs[f] << [line_starts[f][l - 1] + m.size - 1, '']
    elsif l >= 1 && !m.empty?
      # not a trailing-comma list: the item was alone between its lines
      nil
    end
  end
end

# --- diagnostic codes ------------------------------------------------------

%w[compiler/GHC/Types/Error/Codes.hs ghc/GHCi/UI/Exception.hs].each do |f|
  cons.each do |q|
    o = occ_of.(q)
    next unless text[f] =~ /^(\s*\w+DiagnosticCode\s+"#{Regexp.escape(o)}"\s*=\s*)(\d+)\s*$/
    outdated << [f, $~.begin(2)]
  end
end

# --- apply -----------------------------------------------------------------

changed = (dels.keys + del_line_set.keys + subs.keys + outdated.map(&:first)).uniq
changed.each do |f|
  t = text[f].dup
  ranges = del_line_set[f].map { |l| [line_starts[f][l - 1], line_starts[f][l] || t.size] } + dels[f]
  merged = ranges.sort.each_with_object([]) do |(a, b), acc|
    if acc.any? && a <= acc[-1][1] then acc[-1][1] = [acc[-1][1], b].max
    else acc << [a, b]
    end
  end
  inside = ->(p) { merged.any? { |a, b| p >= a && p < b } }
  reps = subs[f].map { |p, c| [p, p + 1, c] } + outdated.select { |g, _| g == f }.map { |_, p| [p, p, 'Outdated '] }
  edits = merged.map { |a, b| [a, b, ''] } + reps.reject { |p, _, _| inside.(p) }
  starts = line_starts[f].to_set
  # applied from the end; the positions where text went missing, in the
  # edited text's own offsets, are where blank lines may be left behind
  points = []
  edits.sort_by { |a, b, _| [-a, -b] }.each do |a, b, x|
    t[a...b] = x
    shift = x.size - (b - a)
    points.map! { |p, i| [p > a ? p + shift : p, i] }
    # a deletion that is not whole lines leaves the rest of its line
    points << [a, !(starts.include?(a) && starts.include?(b))] if x.empty?
  end
  # a line an edit inside it left blank goes, with trailing blanks of a
  # line edited inside; a blank line right after a deletion goes when the
  # line before it is blank too
  out = []
  pos = 0
  t.each_line do |l|
    s = pos
    pos += l.size
    if points.any? { |p, i| (i ? p >= s : p > s) && p < pos }
      next if l.strip.empty?
      l = l.rstrip + "\n"
    end
    next if l.strip.empty? && points.any? { |p, _| p == s } && (out.empty? || out.last.strip.empty?)
    out << l
  end
  File.write(f, out.join)
end

puts "edited #{changed.size} files; #{del_line_set.values.sum(&:size)} lines and #{dels.values.sum(&:size)} spans deleted, " \
     "#{outdated.size} codes outdated"
puts "by hand (#{hand.uniq.size}):"
hand.uniq.sort.each { |f, l, why| puts "  #{f}:#{l}: #{why}" }
