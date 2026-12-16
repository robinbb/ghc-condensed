#!/usr/bin/env ruby
# frozen_string_literal: true
# Differential test of the X86 CodeGen restructuring and ConstantFold's
# chunked rules: the same sources compiled to assembly (-S) by HEAD's
# compiler (built in the live root with the compiler changes stashed, its
# binary and libHSghc snapshotted under the scratchpad as headghc, run
# with LD_LIBRARY_PATH and -B) and by this change's (newghc), then compared
# byte for byte. The limit is pinned to 10,000 on both sides, so the
# checker does the same work and the compiler's allocation per compilation
# (+RTS -s) differs only by the restructured code. The sample: every
# SIMD test under two instruction-set flag sets, and the compiler modules
# listed in _build-work/asm-sample.txt, compiled one-shot with the build's
# flags (the cached command line) at -O2.
#   asm-diff.rb old|new|compare
require 'shellwords'
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
S = '/tmp/claude-1000/-home-anon-repos-robinbb-ghc-condensed/c9c7574b-bb60-4e65-9776-df418a6fa15a/scratchpad'
Dir.chdir(ROOT)
side = ARGV[0]
OUT = File.join(S, 'asm')
libdir = File.join(ROOT, '_build-lateccs/stage1/lib')
sodir = Dir.glob(File.join(libdir, 'x86_64-linux-ghc-*')).first or abort 'no lib dir'
case side
when 'old', 'new'
  snap = File.join(S, side == 'old' ? 'headghc' : 'newghc')
  ghc = File.join(snap, 'ghc')
  env = { 'LD_LIBRARY_PATH' => "#{snap}:#{sodir}" }
  extra = ["-B#{libdir}", '-fmax-pmcheck-models=10000']
when 'compare'
  # the assembly files alone: the private interface copies carry each
  # compiler's own fingerprints
  o, = Open3.capture2('diff', '-r', '-q', '-x', 'hi', '-x', 'o-simd-*', File.join(OUT, 'old'), File.join(OUT, 'new'))
  files = Dir.glob(File.join(OUT, 'old', '*.s')).size
  puts "#{files} assembly files; differences:"
  puts o.empty? ? '  none' : o
  # the same files with every local label renumbered by first appearance:
  # what still differs is code, not GHC's unique numbering
  norm = lambda do |path|
    seen = {}
    File.read(path).gsub(/\.L([a-zA-Z])([0-9A-Za-z]+)/) do
      seen[Regexp.last_match(0)] ||= seen.size
      ".L#{Regexp.last_match(1)}##{seen[Regexp.last_match(0)]}"
    end
  end
  still = Dir.glob(File.join(OUT, 'old', '*.s')).sort.select do |a|
    b = File.join(OUT, 'new', File.basename(a))
    File.exist?(b) && norm.call(a) != norm.call(b)
  end
  puts "#{still.size} differ after label renumbering" + (still.empty? ? '' : ': ' + still.map { |a| File.basename(a) }.join(' '))
  old = File.readlines(File.join(OUT, 'alloc-old.txt')).to_h { |l| b, f = l.split(' ', 2); [f.strip, b.to_i] }
  new = File.readlines(File.join(OUT, 'alloc-new.txt')).to_h { |l| b, f = l.split(' ', 2); [f.strip, b.to_i] }
  common = old.keys & new.keys
  to = common.sum { |k| old[k] }
  tn = common.sum { |k| new[k] }
  puts format("compiler allocation over %d compilations: old %.2f GB, new %.2f GB (%+.2f%%)", common.size, to / 1e9, tn / 1e9, 100.0 * (tn - to) / to)
  common.map { |k| [k, 100.0 * (new[k] - old[k]) / old[k]] }.sort_by { |_, d| -d.abs }.first(8).each { |k, d| puts format('  %+7.2f%%  %s', d, k) }
  exit
else abort 'asm-diff.rb old|new|compare'
end
dest = File.join(OUT, side)
FileUtils.rm_rf(dest) if dest.start_with?(OUT)
FileUtils.mkdir_p(dest)
jobs = []
# the SIMD tests, from their directory, under the testsuite's default and
# a wide instruction set
Dir.glob('testsuite/tests/simd/should_run/*.hs').sort.each do |f|
  { 'base' => [], 'avx2' => %w[-msse4.2 -mavx2] }.each do |tag, fl|
    jobs << [File.dirname(f), [*extra, '-O2', '-fforce-recomp', '-S', *fl, File.basename(f), '-o',
                               File.join(dest, "simd-#{tag}-#{File.basename(f, '.hs')}.s"),
                               # an output directory per compilation: every test is module Main,
                               # and a stray Main.hi read by a parallel compilation shifts the
                               # uniques of everything after it
                               '-outputdir', File.join(dest, "o-simd-#{tag}-#{File.basename(f, '.hs')}")]]
  end
end
# compiler modules with the build's flags
args = Shellwords.split(File.read('_build-work/pmc-build-compiler.cmd').sub(/\A.*Command line: /, ''))
args.shift
flags = []
until args.empty?
  a = args.shift
  case a
  when '-dynamic-too', '-haddock', '-c' then next
  when '-o' then args.shift
  else flags << a
  end
end
flags.pop
# a private copy of the build's interfaces (the hi-new snapshot, taken
# before the HEAD build rewrote the live build's): -S writes a module's
# interface to the output directory
hidir = File.join(dest, 'hi')
build = File.join(S, 'hi-new')
system('rsync', '-a', '--include=*/', '--include=*.hi', '--include=*.hi-boot', '--exclude=*', "#{build}/", "#{hidir}/") or abort 'rsync failed'
i = flags.index('-outputdir') or abort 'no -outputdir in the template'
flags[i + 1] = hidir
File.readlines('_build-work/asm-sample.txt').map(&:strip).reject(&:empty?).each do |m|
  jobs << ['.', [*extra, *flags, '-S', m, '-o', File.join(dest, m.tr('/', '_').sub(/\.hs\z/, '.s'))]]
end
queue = Queue.new
jobs.each { |j| queue << j }
failures = Queue.new
allocs = Queue.new
8.times.map do
  Thread.new do
    loop do
      cwd, argv = (queue.pop(true) rescue nil)
      break unless argv
      o, s = Open3.capture2e(env, ghc, *argv, '+RTS', '-s', '-RTS', chdir: cwd)
      failures << [argv.last(3).first, o.lines.first(3).join] unless s.success?
      # the compiler's own allocation, a deterministic measure of its cost
      bytes = o[/([0-9,]+) bytes allocated in the heap/, 1].to_s.delete(',')
      allocs << [argv[argv.index('-o') + 1].sub(dest + '/', ''), bytes.to_i]
    end
  end
end.each(&:join)
fails = []
fails << failures.pop until failures.empty?
puts "#{side}: #{jobs.size} compilations, #{fails.size} failed"
fails.each { |f, o| puts "  #{f}: #{o.strip}" }
rows = []
rows << allocs.pop until allocs.empty?
File.write(File.join(OUT, "alloc-#{side}.txt"), rows.sort.map { |f, b| "#{b} #{f}" }.join("\n") + "\n")
puts "allocation recorded for #{rows.size} compilations"
