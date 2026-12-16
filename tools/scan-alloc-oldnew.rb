#!/usr/bin/env ruby
# frozen_string_literal: true
# The cost of the precise check on the compiler's own sources, old compiler
# against new: every compiler module typechecked one-shot (-c -fno-code)
# with Hadrian's flags (the cached command line, as scan-alloc-pmc.rb) by
# HEAD's compiler (the headghc snapshot, throttling at its default of 30)
# and by this change's (newghc, precise up to 10,000), recording the bytes
# each allocated (+RTS -s, which the machine's load does not disturb).
# compare prints the totals and the modules whose allocation grew most:
# the attribution of haddock.compiler's increase, module by module.
#   scan-alloc-oldnew.rb old|new|compare [--jobs N]
require 'shellwords'
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
S = '/tmp/claude-1000/-home-anon-repos-robinbb-ghc-condensed/c9c7574b-bb60-4e65-9776-df418a6fa15a/scratchpad'
Dir.chdir(ROOT)
jobs = 8
if (i = ARGV.index('--jobs'))
  jobs = ARGV[i + 1].to_i
  ARGV.slice!(i, 2)
end
side = ARGV[0]
OUT = File.join(S, 'alloc')
libdir = File.join(ROOT, '_build-lateccs/stage1/lib')
sodir = Dir.glob(File.join(libdir, 'x86_64-linux-ghc-*')).first or abort 'no lib dir'
def table(side)
  File.readlines("_build-work/scan-alloc-#{side}.txt").to_h { |l| b, f = l.split(' ', 2); [f.strip, b.to_i] }
end
case side
when 'old', 'new'
  snap = File.join(S, side == 'old' ? 'headghc' : 'newghc')
  ghc = File.join(snap, 'ghc')
  env = { 'LD_LIBRARY_PATH' => "#{snap}:#{sodir}" }
  extra = ["-B#{libdir}"]
when 'compare'
  old = table('old')
  new = table('new')
  common = old.keys & new.keys
  to = common.sum { |k| old[k] }
  tn = common.sum { |k| new[k] }
  puts format('%d modules measured on both sides (old %d, new %d)', common.size, old.size, new.size)
  puts format('total: old %.1f GB, new %.1f GB (%+.1f GB, %+.1f%%)', to / 1e9, tn / 1e9, (tn - to) / 1e9, 100.0 * (tn - to) / to)
  deltas = common.map { |k| [k, new[k] - old[k], old[k]] }
  grown = deltas.select { |_, d, _| d > 1e8 }
  puts format('%d modules grew by more than 0.1 GB, together %+.1f GB', grown.size, grown.sum { |_, d, _| d } / 1e9)
  puts '--- largest growth (GB)'
  deltas.sort_by { |_, d, _| -d }.first(25).each do |k, d, o|
    puts format('  %-62s %+6.2f (from %5.2f)', k.sub('_build-lateccs/stage1/compiler/build/', 'gen:'), d / 1e9, o / 1e9)
  end
  puts '--- largest shrink (GB)'
  deltas.sort_by { |_, d, _| d }.first(5).each do |k, d, o|
    puts format('  %-62s %+6.2f (from %5.2f)', k.sub('_build-lateccs/stage1/compiler/build/', 'gen:'), d / 1e9, o / 1e9)
  end
  exit
else abort 'scan-alloc-oldnew.rb old|new|compare [--jobs N]'
end
args = Shellwords.split(File.read('_build-work/pmc-build-compiler.cmd').sub(/\A.*Command line: /, ''))
args.shift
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
# a private copy of the build's interfaces, so nothing is written into the
# live build directory
hidir = File.join(OUT, side, 'hi')
FileUtils.mkdir_p(hidir)
build = '_build-lateccs/stage1/compiler/build'
system('rsync', '-a', '--include=*/', '--include=*.hi', '--include=*.hi-boot', '--exclude=*', "#{File.join(S, 'hi-new')}/", "#{hidir}/") or abort 'rsync failed'
i = flags.index('-outputdir') or abort 'no -outputdir in the template'
flags[i + 1] = hidir
files = `git ls-files compiler`.lines.map(&:strip).select { |f| f.end_with?('.hs') }
files += Dir.glob("#{build}/GHC/**/*.hs")
queue = Queue.new
files.each { |f| queue << f }
results = Queue.new
failures = Queue.new
jobs.times.map do
  Thread.new do
    loop do
      f = (queue.pop(true) rescue nil)
      break unless f
      o, s = Open3.capture2e(env, ghc, *extra, *flags, '-fno-code', '+RTS', '-s', '-RTS', f)
      bytes = o[/([0-9,]+) bytes allocated in the heap/, 1].to_s.delete(',').to_i
      if s.success? && !o.include?('GHC-61505')
        results << [f, bytes]
      else
        failures << [f, o.lines.grep(/error/).first(2).join]
      end
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
fails = []
fails << failures.pop until failures.empty?
File.write("_build-work/scan-alloc-#{side}.txt", rows.sort.map { |f, b| "#{b} #{f}" }.join("\n") + "\n")
puts "#{side}: #{rows.size} modules measured, #{fails.size} failed, total #{format('%.1f', rows.sum { |_, b| b } / 1e9)} GB"
fails.each { |f, o| puts "  #{f}: #{o.strip}" }
