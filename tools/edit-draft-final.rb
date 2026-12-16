#!/usr/bin/env ruby
# frozen_string_literal: true
# The commit draft after the final round: the fourth build, the final
# testsuite run, the fresh-dist tier timings and the line count. Each
# replacement is applied to a paragraph joined on one line, which is then
# greedy-filled at 76; aborts on a miss.
Dir.chdir('/home/anon/repos/robinbb/ghc-condensed')
p = '_build-work/commit-pmc.txt'
paras = File.read(p).split("\n\n")
def wrap(b)
  out = []
  cur = +''
  b.split(/\s+/).each do |w|
    if cur.empty? then cur = w.dup
    elsif cur.size + 1 + w.size <= 76 then cur << ' ' << w
    else out << cur; cur = w.dup
    end
  end
  out << cur
  out.join("\n")
end
edits = [
  ["Build: incremental with `--keep-going`, 743 s, 0 warnings up; three rounds, since a build stops at one module per layer.",
   "Build: incremental with `--keep-going`, 743 s, 0 warnings up; three rounds, since a build stops at one module per layer, and a fourth for the X86 CodeGen restructuring, 361 s, 0 up."],
  ["Run: 11,137 tests, three unexpected failures fixed and rerun green (the two expectations and anna), five stat increases, this message's.",
   "Run: 11,137 tests, three unexpected failures fixed and rerun green (the two expectations and anna), five stat increases, this message's; the final round, 11,138 tests, the five stat increases and nothing else."],
  ["pandoc and the four packages it blocked included.",
   "pandoc and the four packages it blocked included. The final round on a fresh dist: 757, 1,521 and 1,349 s, the builds 196 and 165 s, 500, 14 and 142 s, 235, 3, 3 and 209 s (the previous fresh run 191 and 156, 485, 13 and 135, 230, 3, 3 and 199), clean."],
  ["Lines: +338 −197 in 26 files; the corpus (7 files) is outside the count.",
   "Lines: +930 −783 in 26 files; the corpus (7 files, +146 −95) is outside the count."]
]
edits.each do |old, new|
  hits = paras.each_index.select { |i| paras[i].gsub("\n", ' ').include?(old) }
  abort "#{hits.size} paragraphs match #{old[0, 40].inspect}" unless hits.size == 1
  i = hits.first
  paras[i] = wrap(paras[i].gsub("\n", ' ').sub(old) { new })
end
File.write(p, paras.join("\n\n"))
puts "edited #{p}: #{edits.size} replacements"
