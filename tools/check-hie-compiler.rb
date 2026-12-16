#!/usr/bin/env ruby
# frozen_string_literal: true
# One-shot typecheck (-c -fno-code) of the compiler modules the working tree
# changed, with the stage0 compiler and the cached build flags, against the
# interfaces of the last build: a syntax, scope or type error the rewrite
# introduced shows here before a build (a leftover use of a deleted name
# does not, since the old interfaces still export it). Logs under
# _build-work/check-hie/compiler/.
require 'shellwords'
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
OUT = File.join(ROOT, '_build-work', 'check-hie', 'compiler')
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
flags.pop
files = `git diff --name-only -- compiler`.lines.map(&:strip).select { |f| f.end_with?('.hs') }
files = ARGV unless ARGV.empty?
queue = Queue.new
files.each { |f| queue << f }
results = Queue.new
20.times.map do
  Thread.new do
    loop do
      f = (queue.pop(true) rescue nil)
      break unless f
      o, e, s = Open3.capture3(ghc, *flags, '-fno-code', f)
      File.write(File.join(OUT, f.tr('/', '_') + '.log'), o + e)
      results << [f, s.exitstatus, (o + e).lines.grep(/error:/).map(&:strip)]
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
bad = rows.select { |_, st, _| st != 0 }
puts "#{rows.size} modules, #{bad.size} failed"
bad.sort.each { |f, _, errs| puts "  #{f}"; errs.first(3).each { |x| puts "    #{x}" } }
