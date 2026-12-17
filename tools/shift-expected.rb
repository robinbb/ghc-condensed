#!/usr/bin/env ruby
# frozen_string_literal: true
# Pre-shifts the line numbers in the expected outputs of the tests whose
# sources the rewrite changed: for each changed source under the test
# roots, the hunks of its diff against HEAD give the mapping of old line
# numbers to new ones, and every .stderr/.stdout beside it that names the
# source (file:L:C, file:L:C-C, file:(L,C)-(L,C), and the `NN |` excerpt
# lines of such a diagnostic) is rewritten with the shifted lines. A
# diagnostic on a line the rewrite changed keeps its number; its excerpt
# text is for --test-accept. With file arguments, only those sources.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
roots = ['testsuite/tests'] + Dir.glob('libraries/*/tests')
changed = `git diff --name-only -- #{roots.join(' ')}`.split("\n").select { |f| f =~ /\.(hs|lhs|hsc|hs-boot|hsig|bkp)\z/ && File.exist?(f) }
changed = ARGV unless ARGV.empty? # only these sources
total = 0
changed.each do |src|
  hunks = `git diff -U0 -- #{src}`.scan(/^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@/).map do |a, b, c, d|
    [a.to_i, (b || '1').to_i, c.to_i, (d || '1').to_i]
  end
  next if hunks.empty?
  mapping = lambda do |old|
    delta = 0
    hunks.each do |oa, ob, na, nb|
      ob = 1 if ob.zero? && nb > 0 && false
      if ob.zero? # pure insertion before old line oa+1
        delta += nb if old > oa
      elsif old < oa
        break
      elsif old < oa + ob
        return old + delta # inside a changed range: keep
      else
        delta += nb - ob
      end
    end
    old + delta
  end
  base = File.basename(src)
  dir = File.dirname(src)
  Dir.glob(File.join(dir, '*.{stderr,stdout}{,-*}')).each do |exp|
    s = File.read(exp)
    next unless s.include?(base)
    lines = s.lines
    out = []
    last_loc = -10
    lines.each_with_index do |l, i|
      if l.include?(base)
        l = l.gsub(/#{Regexp.escape(base)}:(\d+):(\d+)(-\d+)?/) { "#{base}:#{mapping.call(Regexp.last_match(1).to_i)}:#{Regexp.last_match(2)}#{Regexp.last_match(3)}" }
        l = l.gsub(/#{Regexp.escape(base)}:\((\d+),(\d+)\)-\((\d+),(\d+)\)/) { "#{base}:(#{mapping.call(Regexp.last_match(1).to_i)},#{Regexp.last_match(2)})-(#{mapping.call(Regexp.last_match(3).to_i)},#{Regexp.last_match(4)})" }
        last_loc = i
      elsif i - last_loc <= 4 && l =~ /\A(\s*)(\d+)( \|.*)\z/m
        l = "#{Regexp.last_match(1)}#{mapping.call(Regexp.last_match(2).to_i)}#{Regexp.last_match(3)}"
      end
      out << l
    end
    t = out.join
    next if t == s
    File.write(exp, t)
    total += 1
    puts exp
  end
end
puts "#{total} expected files shifted"
