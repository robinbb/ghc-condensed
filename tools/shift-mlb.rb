# frozen_string_literal: true
# Pre-shift the expected outputs of the testsuite for lines deleted from
# their sources: from `git diff -U0 HEAD -- testsuite`, for each edited
# source with deleted lines (and no insertions), every `Base.ext:L:` or
# `Base.ext:(L,` position after a deleted line in the expected files of the
# same directory moves up by the number of deleted lines before it.
#   shift-dt.rb [--dry]
Dir.chdir('/home/anon/repos/robinbb/ghc-condensed')
dry = ARGV.include?('--dry')
diff = `git diff -U0 HEAD -- testsuite`
file = nil; deleted = Hash.new { |h, k| h[k] = [] }; inserted = Hash.new(0)
diff.each_line do |l|
  if l =~ /\A\+\+\+ b\/(.*)/ then file = $1
  elsif l.start_with?("+++ /dev/null") then file = nil
  elsif file.nil? then next
  elsif l =~ /\A@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@/
    old_start, old_n, new_n = $1.to_i, ($2 || '1').to_i, ($4 || '1').to_i
    inserted[file] += new_n
    old_n.times { |k| deleted[file] << old_start + k } if new_n.zero?
    # a hunk that changes lines in place (old_n == new_n) shifts nothing
    deleted[file].concat((old_start...(old_start + old_n - new_n)).to_a) if new_n.positive? && old_n > new_n
  end
end
deleted.each do |f, dels|
  next if dels.empty?
  base = File.basename(f); dir = File.dirname(f)
  Dir.glob(File.join(dir, '*')).select { |e| e =~ /\.(stderr|stdout)(-ws-\d+|-[a-z0-9]+)?\z/ }.each do |e|
    text = File.read(e)
    out = text.gsub(/\b#{Regexp.escape(base)}:(\d+)(:|,|\(\d)/) { |m| "#{base}:#{$1.to_i - dels.count { |d| d < $1.to_i }}#{$2}" }
    out = out.gsub(/\b#{Regexp.escape(base)}:\((\d+),(\d+)\)-\((\d+),(\d+)\)/) { "#{base}:(#{$1.to_i - dels.count { |d| d < $1.to_i }},#{$2})-(#{$3.to_i - dels.count { |d| d < $3.to_i }},#{$4})" }
    next if out == text
    puts "#{e}: shifted for #{dels.size} deleted line(s) of #{base}"
    File.write(e, out) unless dry
  end
end
