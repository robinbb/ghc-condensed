#!/usr/bin/env ruby
# frozen_string_literal: true
# The round's results into the commit draft (testsuite rerun, tiers,
# lines) and the DELETED-WARNINGS.md entry's Lines field; touched
# paragraphs refilled greedily at 76.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'

def fill(text, width = 76)
  words = text.split(/\s+/)
  lines = []
  cur = +''
  words.each do |w|
    if cur.empty?
      cur = w.dup
    elsif cur.size + 1 + w.size <= width
      cur << ' ' << w
    else
      lines << cur
      cur = w.dup
    end
  end
  lines << cur unless cur.empty?
  lines.join("\n") + "\n"
end

def edit(path)
  f = File.join(ROOT, path)
  s = File.read(f)
  t = yield s.dup
  raise "#{path}: unchanged" if t == s
  File.write(f, t)
  puts "#{path}: edited"
end

def repara(s, key)
  paras = s.split("\n\n", -1)
  i = paras.index { |p| p.include?(key) }
  raise "paragraph with #{key.inspect} not found" unless i
  paras[i] = yield(paras[i]).strip
  paras[i] = fill(paras[i]).chomp
  paras.join("\n\n")
end

edit('_build-work/commit-iru.txt') do |s|
  s = repara(s, 'nothing else; TESTSUITE.') do |p|
    p.sub('nothing else; TESTSUITE.', 'nothing else; the rerun of the three on the final tree passes (the accept of overloadedrecfldsfail06b\'s stderr moves its one diagnostic to the update\'s new column).')
  end
  s = repara(s, 'Tiers on a fresh dist: TIERS.') do |p|
    p.sub('Tiers on a fresh dist: TIERS.', 'Tiers on a fresh dist: 728, 1,471 and 1,306 s of wall time (the previous fresh run 717, 1,485 and 1,335; the builds 194 and 158 s, 487, 13 and 136 s, 228, 3, 3 and 200 s against 182 and 159, 486, 13 and 134, 228, 3, 3 and 199), every suite passing but the failures the manifest expects; hledger-ui and the fifty components the scan could not typecheck are among the passes, so the scan\'s 15 sites were the corpus\'s all.')
  end
  s = repara(s, 'DELETED-WARNINGS.md: count 16, the entry.') do |p|
    'DELETED-WARNINGS.md: count 16, the entry. Lines: +366 −288 in 68 files; the corpus (70 files, +90 −97) and Hadrian (1 file, +1 −3) are outside the count.'
  end
  s
end

edit('DELETED-WARNINGS.md') do |s|
  old = "- Lines: +349 −282, net +67 (the matches before the updates, the Var\n  setters' panic equations, the users guide's accepted shapes)."
  raise 'lines anchor' unless s.include?(old)
  s.sub(old, "- Lines: +366 −288, net +78 (the matches before the updates, the Var\n  setters' panic equations, the users guide's accepted shapes).")
end
