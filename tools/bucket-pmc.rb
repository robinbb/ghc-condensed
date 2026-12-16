#!/usr/bin/env ruby
# frozen_string_literal: true
# For every compiler module the scan found over the model limit
# (_build-work/scan-pmc.log), the smallest of a series of limits at which
# the whole module passes, with the wall time of the typecheck at the
# default (failing) and at the passing limit. Same compiler and flags as
# scan-compiler-pmc.rb (the cached command line). Output: a table on
# stdout, sorted by the limit needed.
require 'shellwords'
require 'open3'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
BUCKETS = (ENV["BUCKETS"] || "50,100,200,500,1000,2000,5000,10000,20000").split(",").map(&:to_i).freeze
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
files = File.read('_build-work/scan-pmc.log')[/--- over the limit\n(.*?)\n--- failing/m, 1].lines.map(&:strip).reject(&:empty?)
files = ARGV unless ARGV.empty?
def try(ghc, flags, file, limit)
  t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  o, e, s = Open3.capture3(ghc, *flags, '-fno-code', "-fmax-pmcheck-models=#{limit}", file)
  secs = Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0
  over = (o + e).include?('GHC-61505')
  [s.exitstatus.zero? && !over, over, secs]
end
queue = Queue.new
files.each { |f| queue << f }
results = Queue.new
20.times.map do
  Thread.new do
    loop do
      f = (queue.pop(true) rescue nil)
      break unless f
      _, _, t30 = try(ghc, flags, f, 30)
      found = nil
      tpass = nil
      BUCKETS.each do |b|
        ok, over, t = try(ghc, flags, f, b)
        if ok
          found = b
          tpass = t
          break
        elsif !over
          found = "fails otherwise at #{b}"
          tpass = t
          break
        end
      end
      results << [f, found || ">#{BUCKETS.last}", t30, tpass]
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
rows.sort_by! { |f, b, _, _| [b.is_a?(Integer) ? b : 1e9, f] }
puts format('%-62s %8s %7s %7s', 'module', 'limit', 's@30', 's@pass')
rows.each { |f, b, t30, tp| puts format('%-62s %8s %7.1f %7s', f.sub('_build-lateccs/stage1/compiler/build/', 'gen:'), b, t30, tp ? format('%.1f', tp) : '-') }
