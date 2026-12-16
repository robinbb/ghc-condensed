#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Find, and with --fix repair, the layout trap of a pattern-variable rewrite:
# a site on a line that opens a layout block (`do`, `of`, `let`, `where`,
# `\case`, `\cases`, `mdo`, `rec`) with the block's first item on the same
# line, where the rewrite changed the line's length before that item, so the
# block's column moved and the continuation lines below, still at the old
# column, now parse as something else (stm046, stm048 and T14066 in the
# testsuite run of 2026-12-12). The lines of the block (every following
# line indented at least to the old column, blank lines skipped) move by the
# same amount.
#
#   ruby tools/layout-shift-um.rb [--fix] [PATH...]
#
# Pairs the old and new lines of each hunk of `git diff -U0` against HEAD
# (restricted to PATH... when given); a hunk that adds or removes lines is
# skipped and reported. A block already moved by hand shows as nothing to
# move when it was moved left, but as a block to move again when it was
# moved right, so check a report before --fix.
fix = ARGV.delete('--fix')
paths = ARGV
diff = `git diff -U0 --no-color -- #{paths.map { |p| "'#{p}'" }.join(' ')}`.force_encoding('BINARY')
KW = /(?<![\w'])(do|of|let|where|mdo|rec)(?![\w'])|\\(case|cases)(?![\w'])/n
hits = 0
skipped = 0
file = nil
hunks = Hash.new { |h, k| h[k] = [] }
cur = nil
diff.each_line do |l|
  if l =~ /\Adiff --git /
    cur = nil
  elsif l =~ %r{\A\+\+\+ b/(.*)}
    file = $1.chomp
    cur = nil
  elsif l =~ /\A@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@/
    cur = { old_start: $1.to_i, old_n: ($2 || 1).to_i, new_start: $3.to_i, new_n: ($4 || 1).to_i, old: [], new: [] }
    hunks[file] << cur
  elsif cur && l.start_with?('-')
    cur[:old] << l[1..].chomp
  elsif cur && l.start_with?('+')
    cur[:new] << l[1..].chomp
  end
end
hunks.each do |f, hs|
  next unless f =~ /\.(l?hs|hsc|x|y|script)\z/
  nl = File.binread(f).split("\n", -1)
  changed = false
  hs.each do |h|
    if h[:old_n] != h[:new_n]
      skipped += 1
      puts "skip #{f}:#{h[:new_start]}: hunk adds or removes lines"
      next
    end
    h[:old].each_with_index do |o, k|
      n = h[:new][k]
      i = h[:new_start] - 1 + k
      next if o == n || o.length == n.length
      code = o.sub(/--.*\z/n, '')
      o.to_enum(:scan, KW).map { Regexp.last_match }.each do |m|
        next if m.begin(0) >= code.length
        rest = o[m.end(0)..]
        item = rest[/\A[ \t]*(\S)/n, 1]
        next unless item && rest !~ /\A[ \t]*(--|\{)/n
        oc = m.end(0) + rest.index(item)
        kw_new = n.index(m[0], [m.begin(0) + (n.length - o.length), 0].max) || n.index(m[0])
        next unless kw_new
        nrest = n[(kw_new + m[0].length)..]
        nitem = nrest[/\A[ \t]*(\S)/n, 1]
        next unless nitem
        nc = kw_new + m[0].length + nrest.index(nitem)
        d = nc - oc
        next if d.zero?
        j = i + 1
        block = []
        while j < nl.size
          l = nl[j]
          if l.strip.empty?
            j += 1
            next
          end
          ind = l[/\A[ \t]*/n].length
          break if ind < oc
          block << j
          j += 1
        end
        next if block.empty?
        hits += 1
        puts "#{f}:#{i + 1}: `#{m[0]}` block column #{oc + 1} -> #{nc + 1} (#{d > 0 ? '+' : ''}#{d}); #{block.size} line(s) #{fix ? 'moved' : 'to move'}"
        next unless fix
        block.each do |x|
          if d > 0
            nl[x] = ' ' * d + nl[x]
          else
            abort "#{f}:#{x + 1}: cannot dedent by #{-d}" unless nl[x].start_with?(' ' * -d)
            nl[x] = nl[x][-d..]
          end
        end
        changed = true
      end
    end
  end
  File.binwrite(f, nl.join("\n")) if changed
end
puts "#{hits} block(s) #{fix ? 'moved' : 'found'}, #{skipped} hunk(s) skipped"
