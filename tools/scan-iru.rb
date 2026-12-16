#!/usr/bin/env ruby
# frozen_string_literal: true
# One-shot typecheck (-c -fno-code) of the compiler modules that carried a
# -Wno-incomplete-record-updates pragma, with the compiler Hadrian uses for
# its Stage1 build (_build-lateccs/stage0/bin/ghc, still flagged) and that
# build's flags (the cached command line), -Wincomplete-record-updates
# forced: the sites the pragmas hid. Logs under _build-work/scan-iru/, the
# warning locations on stdout.
require 'shellwords'
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
OUT = File.join(ROOT, '_build-work', 'scan-iru')
FileUtils.mkdir_p(OUT)
line = File.read('_build-work/pmc-build-compiler.cmd')
args = Shellwords.split(line.sub(/\A.*Command line: /, ''))
ghc = args.shift
flags = []
until args.empty?
  a = args.shift
  case a
  when '-dynamic-too', '-haddock' then next
  when '-o' then args.shift
  when /\A-O/ then next
  else flags << a
  end
end
flags.pop # the source file
files = ARGV
queue = Queue.new
files.each { |f| queue << f }
results = Queue.new
files.size.times.map do
  Thread.new do
    loop do
      f = (queue.pop(true) rescue nil)
      break unless f
      t = Time.now
      o, e, s = Open3.capture3(ghc, *flags, '-Wincomplete-record-updates', '-fno-code', f)
      File.write(File.join(OUT, f.tr('/', '_') + '.log'), o + e)
      sites = (o + e).scan(/^(\S+:\d+:\d+): warning: \[GHC-62161\] \[-Wincomplete-record-updates/).flatten
      results << [f, s.exitstatus, (Time.now - t).round, sites]
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
rows.sort_by(&:first).each do |f, st, secs, sites|
  puts "#{f}: exit #{st}, #{secs} s, #{sites.size} sites"
  sites.each { |x| puts "  #{x}" }
end
