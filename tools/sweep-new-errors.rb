#!/usr/bin/env ruby
# frozen_string_literal: true
# The errors a rewrite introduced in the test roots: the sites of a second
# sweep (after the edit, with the error codes to watch) whose task showed no
# error of that code in the first sweep (before the edit). A file that never
# typechecked alone, or failed for another reason, shows the same codes in
# both runs and drops out.
#   ruby sweep-new-errors.rb BEFORE_OUTDIR AFTER_OUTDIR
before, after = ARGV
abort 'sweep-new-errors.rb BEFORE AFTER' unless before && after
codes_before = {}
Dir.glob(File.join(before, 'o', '*', 'output.txt')).each do |f|
  label = File.basename(File.dirname(f))
  codes_before[label] = File.read(f).scan(/: error: \[GHC-(\d+)\]/).flatten.uniq
end
File.foreach(File.join(after, 'sites.txt')) do |l|
  loc, code, label = l.chomp.split("\t")
  key = label.gsub(%r{[^A-Za-z0-9_.-]}, '_')
  old = codes_before[key]
  next if old.nil? # a task that did not exist before
  next if old.include?(code)
  puts "#{loc}\t#{code}\t#{label}"
end
