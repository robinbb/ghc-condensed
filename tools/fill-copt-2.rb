#!/usr/bin/env ruby
# frozen_string_literal: true
# The round's results into the Coercion/Opt commit draft (testsuite, the
# haddock figure, the tiers, the line count, the Metric Increase block
# carried forward) and into CLAUDE.md's haddock sentence, rewrapped at
# 76. Exact replacements; aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
def rep(s, old, new, what)
  abort "#{what}: #{s.scan(old).size} matches for #{old[0, 50].inspect}" unless s.scan(old).size == 1
  s.sub(old) { new }
end
def fill(text)
  out = []
  cur = +''
  text.split(/\s+/).each do |w|
    if cur.empty? then cur = w.dup
    elsif cur.size + 1 + w.size <= 76 then cur << ' ' << w
    else out << cur; cur = w.dup
    end
  end
  out << cur
  out.join("\n") + "\n"
end
# the line count of this commit: the tree except hadrian/, external-packages/
# and DELETED-WARNINGS.md
add = del = files = 0
`git diff --numstat`.lines.each do |l|
  a, d, f = l.split("\t")
  next if f.start_with?('hadrian/', 'external-packages/') || f.strip == 'DELETED-WARNINGS.md'
  add += a.to_i; del += d.to_i; files += 1
end
lines = "+#{add} −#{del} in #{files} files"

# ---- the draft -----------------------------------------------------------------
p = '_build-work/commit-copt.txt'
paras = File.read(p).split("\n\n")
abort "draft has #{paras.size} paragraphs" unless paras.size == 3
body = paras[1].gsub("\n", ' ')
body = rep(body, 'testsuite TESTSUITE; tiers on a fresh dist TIERS.',
           'testsuite 11,138 tests, clean, with haddock.compiler at 255.6 GB, 14.8 percent above its baseline of 2026-11-27 and 13.8 GB below the previous round\'s 269.4, twice the 6.5 GB the one-shot typecheck attributed to the pragma (the previous round\'s 27.7 GB stood to its 12.9 in the same ratio, so haddock\'s pass costs about twice what the one-shot measurement shows for the checker\'s work; the Metric Increase block of ca204df2f5 is carried forward, since the suite reads HEAD\'s message alone and no clean-tree run has written notes since 455d83a); tiers on a fresh dist 717, 1,485 and 1,335 s, the builds 182 and 159 s, 486, 13 and 134 s, 228, 3, 3 and 199 s (the previous fresh run 757, 1,521 and 1,349; the builds 196 and 165, 500, 14 and 142, 235, 3, 3 and 209), clean.', 'draft 1')
tail = paras[2].gsub("\n", ' ')
tail = rep(tail, 'CLAUDE.md names the restructuring among the guard-chain fixes and lists the two compiler modules that keep a pragma; DELETED-WARNINGS.md\'s entry says five modules carry one.',
           "CLAUDE.md names the restructuring among the guard-chain fixes, lists the two compiler modules that keep a pragma and gives the haddock figure; DELETED-WARNINGS.md's entry says five modules carry one. Lines: #{lines}.", 'draft 2')
block = "Metric Increase:\n    PmSeriesG\n    PmSeriesT\n    T11195\n    T17836\n    haddock.compiler\n"
File.write(p, paras[0] + "\n\n" + fill(body) + "\n" + fill(tail) + "\n" + block)
puts "draft filled; lines #{lines}"

# ---- CLAUDE.md: the paragraph, joined, edited, rewrapped ---------------------
p = 'CLAUDE.md'
ls = File.read(p).lines
s = ls.index { |l| l.start_with?('The checker never approximates either:') } or abort 'no paragraph'
e = (s...ls.size).find { |i| ls[i] == "\n" } or abort 'no end'
b = ls[s...e].join.gsub("\n", ' ').strip
b = rep(b, "(haddock.compiler shows +21 percent against a baseline of 2026-11-27 that the previous round already sat 8.5 above: the perf notes are written only on a clean tree, so a change's own delta is read from the previous round's test log)",
        "(haddock.compiler shows +14.8 percent against a baseline of 2026-11-27 that the previous round already sat 8.5 above, +21 before Coercion/Opt's restructuring: the perf notes are written only on a clean tree, so a change's own delta is read from the previous round's test log, and that pass costs about twice what a one-shot typecheck measures for the checker's work, in both rounds)", 'claude')
File.write(p, (ls[0...s] + [fill(b)] + ls[e..]).join)
puts 'edited CLAUDE.md'
