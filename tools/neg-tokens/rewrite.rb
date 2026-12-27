#!/usr/bin/env ruby
# frozen_string_literal: true
# Applies the EDIT rows of scan.rb's output, right to left, and prints the
# HAND rows. Paths matching SKIP are left alone and listed.
#   rewrite.rb ROWS [SKIP_REGEX]      (from the repo root)
rows_file, skip = ARGV
abort 'rewrite.rb ROWS [SKIP_REGEX]' unless rows_file
skip = skip && Regexp.new(skip)
rows = File.readlines(rows_file, chomp: true).map { |l| l.split("\t", -1) }
edits = rows.select { |r| r[0] == 'EDIT' }.group_by { |r| r[1] }
n = 0
edits.each do |f, es|
  if skip&.match?(f)
    puts "skipped #{f}"
    next
  end
  lines = File.binread(f).force_encoding('UTF-8').lines
  es.map { |r| [r[2].to_i, r[3].to_i, r[4], r[5]] }.uniq.sort_by { |l, c, k, _| [-l, -c, k == 'ins' ? 0 : 1] }.each do |l, c, k, a|
    s = lines[l - 1]
    if k == 'del'
      s[c - 1, a.to_i] =~ /\A +\z/ or abort "#{f}:#{l}:#{c}: not spaces"
      s[c - 1, a.to_i] = ''
    else
      s.insert(c - 1, a)
    end
    n += 1
  end
  File.binwrite(f, lines.join)
end
puts "#{n} edits in #{edits.size} files"
rows.select { |r| r[0] == 'HAND' }.each { |r| puts "HAND #{r[1..].join(':')}" }
