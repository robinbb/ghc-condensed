#!/usr/bin/env ruby
# frozen_string_literal: true
# Runs neg-tokens (NegTokens.hs beside this file) over every tracked Haskell
# source and over the parsers and lexers generated in a build root and a
# corpus dist, whose grammars it cannot lex, and writes the raw rows.
#   scan.rb NEG_TOKENS OUTDIR BUILD_ROOT DIST [JOBS]
require 'fileutils'
require 'open3'
bin, out, root, dist, jobs = ARGV
abort 'scan.rb NEG_TOKENS OUTDIR BUILD_ROOT DIST [JOBS]' unless dist
jobs = (jobs || 24).to_i
FileUtils.mkdir_p(out)
EXT = /\.(hs|lhs|hsc|hs-boot|hsig|script|bkp|hs-incl)\z/
tracked = `git ls-files -z`.split("\0").grep(EXT).select { |f| File.file?(f) && !File.symlink?(f) }
grammars = `git ls-files -z`.split("\0").grep(/\.(x|y|ly)\z/).map { |f| File.basename(f).sub(/\.\w+\z/, '') }.uniq
generated = [File.join(root, 'stage1'), dist].flat_map do |d|
  `find #{d} -type f -name '*.hs' -not -path '*/logs/*'`.split("\n")
end.select { |f| grammars.include?(File.basename(f, '.hs')) && File.read(f, 4000).b =~ /happy|alex/i }
File.write(File.join(out, 'generated.txt'), generated.join("\n") + "\n")
files = tracked + generated
puts "#{tracked.size} tracked, #{generated.size} generated"
queue = Queue.new
files.shuffle(random: Random.new(1)).each_slice(40) { |s| queue << s }
rows = Queue.new
jobs.times.map do
  Thread.new do
    while (s = (queue.pop(true) rescue nil))
      o, e, st = Open3.capture3(bin, stdin_data: s.join("\n") + "\n")
      rows << o
      rows << "TOOL\t#{s.first}\t#{st.exitstatus}\t#{e.lines.first}\n" unless st.success?
    end
  end
end.each(&:join)
all = +''
all << rows.pop.force_encoding('UTF-8') until rows.empty?
File.write(File.join(out, 'rows.tsv'), all.lines.sort.join)
seen = all.lines.grep(/\A(FILE|LEX)\t/).map { |l| l.split("\t")[1] }
puts "missing: #{(files - seen).size}"
puts (files - seen).first(10)
puts all.lines.map { |l| l[/\A\w+/] }.tally.inspect
