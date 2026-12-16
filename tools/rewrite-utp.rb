#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Rewrite the unused type patterns a measurement reported (the sites of
# -Wunused-type-patterns before its deletion): a type variable bound on
# the left-hand side of a type family equation, a type or data instance
# head, or an associated type default, and not used on the right, becomes
# the wildcard `_`. GHC reports such a variable only when it occurs
# exactly once on the left-hand side (a second occurrence is an equality
# pattern and counts as a use), so replacing that one occurrence changes
# nothing but the name; `_` is accepted in every such position, in a kind
# annotation included (`(_ :: _)`).
#
# The compiler reports a site at the start of the equation's type
# patterns, not at the variable, so the tool reads the left-hand side
# from that point: forward to the `=`, `where` or `::` that ends it at
# bracket depth zero, or to the end of the declaration. A site whose name
# is not found exactly once there is listed for a hand edit and left
# alone.
#
#   rewrite-utp.rb SITES [--dry] [--exclude FILE] [--named FILE]
#
# SITES: path<TAB>line<TAB>col<TAB>name. --log writes each replacement as
# path<TAB>line<TAB>col<TAB>old<TAB>new<TAB>count (the column of the
# replaced token, or of the region for a telescope rename). --exclude lists paths to leave
# alone (a test about the warning). --named lists paths whose variables
# keep their names behind an underscore (`_a`) instead of `_`.
require 'set'

dry = ARGV.delete('--dry')
exclude = Set.new; named = Set.new
if (i = ARGV.index('--exclude')) then exclude = Set.new(File.readlines(ARGV[i + 1]).map(&:strip).reject(&:empty?)); ARGV.slice!(i, 2) end
if (i = ARGV.index('--named')) then named = Set.new(File.readlines(ARGV[i + 1]).map(&:strip).reject(&:empty?)); ARGV.slice!(i, 2) end
log = nil
if (i = ARGV.index('--log')) then log = []; log_path = ARGV[i + 1]; ARGV.slice!(i, 2) end
sites_file = ARGV[0] or abort 'usage: rewrite-utp.rb SITES [--dry] [--exclude FILE] [--named FILE] [--log FILE]'

sites = File.readlines(sites_file).map(&:chomp).reject(&:empty?).map { |l| p, ln, c, n = l.split("\t"); [p, ln.to_i, c.to_i, n] }
sites = sites.group_by { |p, ln, _, n| [p, ln, n] }.map { |_, rows| rows.max_by { |r| r[2] } }
by_file = sites.group_by(&:first)
hand = []; done = 0; skipped = 0; foralls = 0

# The end of the left-hand side, searching from offset `from` in `text`:
# `=`, `where` or `::` at depth zero, or a line break followed by a line
# whose indentation is not deeper than the equation's first line.
def lhs_end(text, from, indent)
  depth = 0; i = from
  while i < text.size
    ch = text[i]
    case ch
    when '(', '[' then depth += 1
    when ')', ']' then depth -= 1
    when "\n"
      nxt = text[i + 1..] || ''
      return i if nxt =~ /\A\s*\z/ || nxt =~ /\A\n/
      ind = nxt[/\A[ \t]*/].size
      return i if ind <= indent && nxt !~ /\A[ \t]*\n/
    when '=' then return i if depth.zero? && text[i + 1] != '=' && text[i + 1] != '>' && text[i - 1] != '=' && text[i - 1] != '/' && text[i - 1] != '<' && text[i - 1] != '>'
    when ':' then return i if depth.zero? && text[i + 1] == ':'
    when 'w' then return i if depth.zero? && text[i, 5] == 'where' && text[i + 5] !~ /[\w']/ && (i.zero? || text[i - 1] !~ /[\w']/)
    when 'd' then return i if depth.zero? && text[i, 8] == 'deriving' && text[i + 8] !~ /[\w']/ && (i.zero? || text[i - 1] !~ /[\w']/)
    end
    i += 1
  end
  text.size
end

by_file.each do |path, fsites|
  if exclude.include?(path) then skipped += fsites.size; next end
  unless File.file?(path) then fsites.each { |s| hand << "#{s[0]}:#{s[1]}:#{s[2]} #{s[3]}: file missing" }; next end
  if path.end_with?('.lhs') then fsites.each { |s| hand << "#{s[0]}:#{s[1]}:#{s[2]} #{s[3]}: literate source" }; next end
  text = File.read(path, encoding: 'UTF-8').scrub
  lines = text.lines
  offsets = [0]; lines.each { |l| offsets << offsets.last + l.size }
  repl = named.include?(path) ? ->(n) { "_#{n}" } : ->(_) { '_' }
  # right to left, so an earlier replacement never moves a later site
  fsites.sort_by { |_, ln, c, n| [-ln, -c, n] }.each do |_, ln, col, name|
    unless lines[ln - 1] then hand << "#{path}:#{ln}:#{col} #{name}: no such line"; next end
    # a site reported at a splice is the spliced equation's, rewritten in
    # the quote or the generator by hand
    # (the text before the column is nothing but the splice's opener; a
    # quoted equation on the same line is rewritten in the quote)
    if lines[ln - 1][0, col - 1] =~ /\A\s*\$?\(?\s*(\[d\|)?\s*\z/ && lines[ln - 1] =~ /\A\s*\$?\(?\s*(\[d\||do\b|return\b|let\b)|\A\$\(/
      hand << "#{path}:#{ln}:#{col} #{name}: reported at a splice #{lines[ln - 1].strip[0, 50].inspect}"; next
    end
    from = offsets[ln - 1] + col - 1
    indent = lines[ln - 1][/\A[ \t]*/].size
    to = lhs_end(text, from, indent)
    region = text[from...to]
    rx = /(?<![\w'.])#{Regexp.escape(name)}(?![\w'])/
    occ = region.enum_for(:scan, rx).map { Regexp.last_match.begin(0) }
    # An explicit `forall` telescope binds the variable once more (and a
    # kind variable may occur only in the telescope and a binder's kind):
    # every occurrence in the left-hand side takes the name behind an
    # underscore, which the telescope still binds.
    # The compiler reports such a site at its binder, so a `forall` stands
    # before the region with no telescope dot between.
    before = text[0...from]
    fa = before.rindex(/(?<![\w'])forall\b/)
    seg = fa ? before[fa..] : nil
    in_telescope = seg && seg !~ /\.\s/ && seg !~ /=/ && seg !~ /\n\S/
    if in_telescope
      # from the `forall` itself to the end of the left-hand side, so a
      # binder reported inside its parentheses `(x :: k)` and a binder
      # that occurs only in the telescope take the name too: a wildcard
      # is never a telescope binder
      to2 = lhs_end(text, fa, indent)
      region2 = text[fa...to2]
      n_occ = region2.scan(rx).size
      if n_occ.zero?
        hand << "#{path}:#{ln}:#{col} #{name}: not found from its forall #{region2.strip[0, 60].inspect}"
        next
      end
      text = text[0...fa] + region2.gsub(rx) { "_#{name}" } + text[to2..]
      log << [path, ln, col, name, "_#{name}", n_occ] if log
      done += 1; foralls += 1
      next
    end
    unless occ.size == 1
      hand << "#{path}:#{ln}:#{col} #{name}: #{occ.size} occurrences in the left-hand side #{region.strip[0, 60].inspect}"
      next
    end
    pos = from + occ.first
    # the line and column of the replacement itself, for shifting the
    # columns an expected output names after it
    rl = offsets.index { |o| o > pos } ; rl = rl ? rl : lines.size
    log << [path, rl, pos - offsets[rl - 1] + 1, name, repl.call(name), 1] if log
    text = text[0...pos] + repl.call(name) + text[(pos + name.size)..]
    done += 1
  end
  File.write(path, text) unless dry
end
File.write(log_path, log.map { |r| r.join("\t") }.join("\n") + "\n") if log && !dry
puts "#{done} sites rewritten in #{by_file.size - (by_file.keys & exclude.to_a).size} files#{dry ? ' (dry)' : ''}, #{foralls} of them renamed under an explicit forall; #{skipped} excluded"
unless hand.empty?
  puts "#{hand.size} for a hand edit:"; puts hand
end
