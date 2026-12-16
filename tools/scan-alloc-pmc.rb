#!/usr/bin/env ruby
# frozen_string_literal: true
# The cost of a -fmax-pmcheck-models default on the compiler's own sources:
# every compiler module typechecked one-shot (-c -fno-code) with the stage0
# compiler and Hadrian's flags (as scan-compiler-pmc.rb) at each given
# limit, recording the bytes the compiler allocated (+RTS -s), which the
# machine's load does not disturb. Prints, per limit, the total over the
# modules that pass at every limit, and the modules whose allocation grows
# most between the lowest and the highest limit. A module pragma overrides
# the command-line limit, as in a build.
#   scan-alloc-pmc.rb LIMIT... [--jobs N]
require 'shellwords'
require 'open3'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
jobs = 8
if (i = ARGV.index('--jobs'))
  jobs = ARGV[i + 1].to_i
  ARGV.slice!(i, 2)
end
limits = ARGV.map(&:to_i)
abort 'scan-alloc-pmc.rb LIMIT... [--jobs N]' if limits.empty?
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
flags.pop
files = `git ls-files compiler`.lines.map(&:strip).select { |f| f.end_with?('.hs') }
files += Dir.glob('_build-lateccs/stage1/compiler/build/GHC/**/*.hs')
alloc = Hash.new { |h, k| h[k] = {} }
limits.each do |n|
  queue = Queue.new
  files.each { |f| queue << f }
  results = Queue.new
  jobs.times.map do
    Thread.new do
      loop do
        f = (queue.pop(true) rescue nil)
        break unless f
        o, e, s = Open3.capture3(ghc, *flags, '-fno-code', "-fmax-pmcheck-models=#{n}", '+RTS', '-s', '-RTS', f)
        bytes = (o + e)[/([0-9,]+) bytes allocated in the heap/, 1].to_s.delete(',').to_i
        over = (o + e).include?('GHC-61505')
        results << [f, s.exitstatus.zero? && !over ? bytes : nil]
      end
    end
  end.each(&:join)
  results.pop.then { |f, b| alloc[f][n] = b } until results.empty?
  puts "limit #{n}: #{alloc.count { |_, h| h[n] }} modules pass"
end
common = alloc.select { |_, h| limits.all? { |n| h[n] } }
limits.each do |n|
  total = common.sum { |_, h| h[n] }
  puts format('limit %-7d total %6.1f GB over %d modules', n, total / 1e9, common.size)
end
lo = limits.min
hi = limits.max
puts "--- largest allocation at #{hi} (GB)"
common.map { |f, h| [f, h[hi] / 1e9] }.sort_by { |_, a| -a }.first(12).each { |f, a| puts format("  %-62s %6.2f", f.sub("_build-lateccs/stage1/compiler/build/", "gen:"), a) }
puts "--- largest growth from #{lo} to #{hi} (GB)"
common.map { |f, h| [f, (h[hi] - h[lo]) / 1e9, h[lo] / 1e9] }.sort_by { |_, d, _| -d }.first(25).each do |f, d, base|
  puts format('  %-62s +%6.2f (from %5.2f)', f.sub('_build-lateccs/stage1/compiler/build/', 'gen:'), d, base)
end
