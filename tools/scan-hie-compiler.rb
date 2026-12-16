#!/usr/bin/env ruby
# frozen_string_literal: true
# One-shot typecheck (-c -fno-code) of every module of the compiler package
# with the compiler Hadrian uses for its Stage1 build (_build-lateccs/
# stage0/bin/ghc) and that build's cached flags
# (_build-work/pmc-build-compiler.cmd), writing a HIE file per module under
# _build-work/scan-hie/compiler/hie: the exact spans and resolved names of
# every use of the partial list functions (head, tail, init, last) that the
# fork deletes. Logs under _build-work/scan-hie/compiler/o/.
require 'shellwords'
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
OUT = File.join(ROOT, '_build-work', 'scan-hie', 'compiler')
FileUtils.mkdir_p(File.join(OUT, 'o'))
FileUtils.mkdir_p(File.join(OUT, 'hie'))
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
files = `git ls-files compiler`.lines.map(&:strip).select { |f| f.end_with?('.hs') }
files += Dir.glob('_build-lateccs/stage1/compiler/build/GHC/**/*.hs')
jobs = (ARGV.first || 20).to_i
queue = Queue.new
files.each { |f| queue << f }
results = Queue.new
jobs.times.map do
  Thread.new do
    loop do
      f = (queue.pop(true) rescue nil)
      break unless f
      t = Time.now
      o, e, s = Open3.capture3(ghc, *flags, '-fno-code', '-fwrite-ide-info', '-hiedir', File.join(OUT, 'hie'), f)
      File.write(File.join(OUT, 'o', f.tr('/', '_') + '.log'), o + e)
      results << [f, s.exitstatus, (Time.now - t).round]
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
bad = rows.select { |_, st, _| st != 0 }
puts "#{rows.size} modules, #{bad.size} failed, #{rows.sum { |r| r[2] }} s total"
bad.sort.each { |f, st, secs| puts "  #{f}: exit #{st}, #{secs} s" }
