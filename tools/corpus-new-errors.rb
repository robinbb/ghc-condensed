#!/usr/bin/env ruby
# frozen_string_literal: true
# The errors a rewrite introduced in the corpus: for each component, the
# error codes in the typecheck output after the edit that the saved output
# from before the edit does not show, with the first such message.
#   ruby corpus-new-errors.rb BEFORE_DIR
before = ARGV[0] or abort 'corpus-new-errors.rb BEFORE_DIR'
Dir.glob('_build-work/typecheck/*/output.txt').sort.each do |f|
  comp = File.basename(File.dirname(f))
  old = File.join(before, "#{comp}.txt")
  next unless File.file?(old)
  codes_before = File.read(old).scan(/: error: \[GHC-(\d+)\]/).flatten.uniq
  after = File.read(f)
  after.scan(/^(\S+:\d+:\d+(?:-\d+)?): error: \[GHC-(\d+)\]\n((?:[ \t].*\n)*)/).each do |loc, code, body|
    next if codes_before.include?(code)
    puts "#{comp}\t#{loc}\t#{code}\t#{body.lines.first.to_s.strip[0, 110]}"
  end
end
