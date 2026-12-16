#!/usr/bin/env ruby
# frozen_string_literal: true
# The rewriter put the imports a replacement needs after a module's last
# import statement, which in a module with CPP can sit inside a
# conditional block (#if MIN_VERSION_base(4,8,0) ... #endif), where the
# compiled branch never sees it. Moves every such added import line
# (NonEmpty alias, Prelude names, expectNonEmpty) that lies at CPP depth
# above zero to just after the module's first import statement, which is
# the unconditional Prelude preamble in this tree.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
ADDED = /\A(>\s*|\s*)import (qualified Data\.List\.NonEmpty as (NE|NEL|NonEmptyList)|Prelude \((maybe|error|\(\.\))(, (maybe|error|\(\.\)))*\)|GHC\.Utils\.Misc \(expectNonEmpty\));?\s*$/
moved = 0
`git diff --name-only`.split("\n").each do |f|
  next unless f =~ /\.(hs|lhs|hsc|x|y|ly)\z/ && File.file?(f)
  added = `git diff -U0 -- #{f}`.lines.select { |l| l.start_with?('+') && !l.start_with?('+++') }.map { |l| l[1..] }
  added = added.select { |l| l =~ ADDED }
  next if added.empty?
  text = File.binread(f)
  text.force_encoding('UTF-8')
  text.force_encoding('ISO-8859-1') unless text.valid_encoding?
  lines = text.lines
  depth = 0
  to_move = []
  lines.each_with_index do |l, i|
    body = l.sub(/\A>\s?/, '')
    case body
    when /\A#\s*if/ then depth += 1
    when /\A#\s*endif/ then depth -= 1 if depth > 0
    end
    to_move << i if depth > 0 && added.include?(l) && body !~ /\A#/
  end
  next if to_move.empty?
  moved_lines = to_move.map { |i| lines[i] }
  to_move.reverse_each { |i| lines.delete_at(i) }
  # the first import statement, and its end (balanced parentheses)
  first = lines.index { |l| l =~ /\A(>\s*|\s*)import\b/ } or abort "#{f}: no import"
  j = first
  depth_p = lines[first].count('(') - lines[first].count(')')
  while depth_p > 0 && j + 1 < lines.size
    j += 1
    depth_p += lines[j].count('(') - lines[j].count(')')
  end
  lines.insert(j + 1, *moved_lines)
  File.binwrite(f, lines.join)
  moved += moved_lines.size
  puts "#{f}: #{moved_lines.size} moved after line #{first + 1}"
end
puts "#{moved} import lines moved"
