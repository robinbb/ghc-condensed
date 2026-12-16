#!/usr/bin/env ruby
# frozen_string_literal: true
# Drop the -Wno-incomplete-record-updates pragmas of the tree: the whole
# pragma line where it names the flag alone (and one of two blank lines it
# leaves), the flag alone where the line carries another option
# (OccurAnal's -cpp). Exact; aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
files = `grep -rl --include='*.hs' -e '-Wno-incomplete-record-updates' compiler utils libraries`.lines.map(&:strip)
abort "#{files.size} files, expected 20" unless files.size == 20
files.each do |f|
  lines = File.read(f).lines
  i = lines.index { |l| l.include?('-Wno-incomplete-record-updates') } or abort "#{f}: no pragma"
  abort "#{f}: two mentions" if lines.count { |l| l.include?('-Wno-incomplete-record-updates') } > 1
  if lines[i] == "{-# OPTIONS_GHC -Wno-incomplete-record-updates #-}\n"
    lines.delete_at(i)
    lines.delete_at(i) if i > 0 && lines[i - 1] == "\n" && lines[i] == "\n"
  elsif lines[i] == "{-# OPTIONS_GHC -cpp -Wno-incomplete-record-updates #-}\n"
    lines[i] = "{-# OPTIONS_GHC -cpp #-}\n"
  else
    abort "#{f}: unexpected line #{lines[i].inspect}"
  end
  File.write(f, lines.join)
  puts "#{f}: line #{i + 1}"
end
