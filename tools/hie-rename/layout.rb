#!/usr/bin/env ruby
# frozen_string_literal: true
#
# The layout trap of a rename, found and with --fix repaired: a renamed
# name before a layout keyword (`do`, `of`, `let`, `where`, `mdo`, `rec`,
# `\case`, `\cases`) whose block's first item sits on the same line moves
# that item, and the block's later lines, still at the old column, then
# parse as something else. A rename adds no lines and no keywords, so the
# k-th keyword of an old line pairs with the k-th of the new one; where
# the first item after it moved by d columns, the following lines indented
# at least to the item's old column (blank lines skipped) move by d. Lines
# of a hunk that adds or removes lines are skipped and listed.
#
#   ruby tools/hie-rename/layout.rb [--fix] PATH...
fix = ARGV.delete('--fix')
KW = /(?<![\w'])(?:do|of|let|where|mdo|rec)(?![\w'])|\\cases?(?![\w'])/

# column (0-based) of the first item after each keyword whose block opens
# on the same line; nil for a keyword ending its line or followed by `{`
def items(line)
  code = line.sub(/--(?![!#$%&*+.\/<=>?@\\^|~:]).*/, '')
  code.to_enum(:scan, KW).map do
    m = Regexp.last_match
    rest = code[m.end(0)..]
    k = rest =~ /\S/
    k.nil? || rest[k] == '{' ? nil : m.end(0) + k
  end
end

diff = `git diff -U0 --no-color -- #{ARGV.map { |p| "'#{p}'" }.join(' ')}`
file = nil
moves = Hash.new { |h, k| h[k] = [] }
skipped = []
old = []
new = []
start = nil
flush = lambda do
  if file && start
    if old.size != new.size
      skipped << "#{file}:#{start}"
    else
      old.zip(new).each_with_index do |(o, n), i|
        a = items(o)
        b = items(n)
        next unless a.size == b.size
        a.zip(b).each { |x, y| moves[file] << [start + i, x, y - x] if x && y && x != y }
      end
    end
  end
  old = []
  new = []
end
diff.each_line do |l|
  if l.start_with?('+++ ')
    flush.call
    file = l[%r{\A\+\+\+ b/(.*)}, 1]
    start = nil
  elsif l =~ /\A@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@/
    flush.call
    start = Regexp.last_match(1).to_i
  elsif l.start_with?('-') && !l.start_with?('---')
    old << l[1..].chomp
  elsif l.start_with?('+')
    new << l[1..].chomp
  end
end
flush.call

count = 0
moves.each do |f, list|
  lines = File.read(f).lines
  # per line, nested blocks: a following line belongs to the innermost
  # moved block whose item column it reaches
  list.group_by(&:first).sort_by { |ln, _| -ln }.each do |ln, ms|
    cols = ms.map { |_, col, d| [col, d] }.sort
    k = ln
    n = 0
    while k < lines.size
      t = lines[k]
      if t.strip.empty?
        k += 1
        next
      end
      ind = t[/\A */].size
      break if ind < cols.first[0]
      d = cols.select { |col, _| col <= ind }.last[1]
      lines[k] = d > 0 ? (" " * d) + t : t.sub(/\A {#{-d}}/, "") if fix
      n += 1
      k += 1
    end
    next if n.zero?
    count += 1
    puts "#{f}:#{ln}: #{cols.map { |col, d| "column #{col + 1} moves #{d.positive? ? "+" : ""}#{d}" }.join(", ")}; #{n} line(s)"
  end
  File.write(f, lines.join) if fix
end
skipped.each { |s| puts "skip #{s}: hunk adds or removes lines" }
puts "#{count} block(s)#{fix ? ' moved' : ''}, #{skipped.size} hunk(s) skipped"
