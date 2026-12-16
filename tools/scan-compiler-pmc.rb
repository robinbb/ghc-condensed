#!/usr/bin/env ruby
# frozen_string_literal: true
# One-shot typecheck (-c -fno-code) of every module of the compiler package
# with the compiler Hadrian uses for its Stage1 build (_build-lateccs/
# stage0/bin/ghc, built from the tree) and that build's flags, taken from a
# "Command line:" of a failed compiler module in build.log and cached in
# _build-work/pmc-build-compiler.cmd. The imported interfaces are the ones
# in _build-lateccs/stage1/compiler/build from the last builds. Finds every
# match over -fmax-pmcheck-models (GHC-61505) in one pass, where a build
# stops at the first failing module of each layer. Logs under
# _build-work/scan-pmc/, a summary on stdout.
require 'shellwords'
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
OUT = File.join(ROOT, '_build-work', 'scan-pmc')
FileUtils.mkdir_p(OUT)
CACHE = '_build-work/pmc-build-compiler.cmd'
line = File.foreach('build.log').find { |l| l.include?('Command line:') && l.include?('-this-package-name ghc') && l.include?(' compiler/GHC/') && !l.include?('-prof') }
line ||= File.exist?(CACHE) ? File.read(CACHE) : nil
abort 'no command line' unless line
File.write(CACHE, line)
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
files = `git ls-files compiler`.lines.map(&:strip).select { |f| f.end_with?('.hs') }
files += Dir.glob('_build-lateccs/stage1/compiler/build/GHC/**/*.hs')
jobs = (ARGV.first || 20).to_i
queue = Queue.new
files.each { |f| queue << f }
results = Queue.new
workers = jobs.times.map do
  Thread.new do
    until queue.empty?
      f = (queue.pop(true) rescue nil)
      break unless f
      o, e, s = Open3.capture3(ghc, *flags, '-fno-code', f)
      log = File.join(OUT, f.tr('/', '_') + '.log')
      File.write(log, o + e)
      codes = (o + e).scan(/(?:error|warning): \[GHC-(\d+)\]/).flatten.tally
      results << [f, s.exitstatus, codes]
    end
  end
end
workers.each(&:join)
rows = []
rows << results.pop until results.empty?
rows.sort_by!(&:first)
limit = rows.select { |_, _, c| c.key?('61505') }
other = rows.select { |_, st, c| st != 0 && !c.key?('61505') }
puts "#{rows.size} modules; #{limit.size} over the model limit; #{other.size} failing otherwise"
puts '--- over the limit'
limit.each { |f, _, _| puts "  #{f}" }
puts '--- failing otherwise (first error code)'
other.each { |f, _, c| puts "  #{f}: #{c.keys.join(' ')}" }
