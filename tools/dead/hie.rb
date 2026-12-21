#!/usr/bin/env ruby
# frozen_string_literal: true
# Writes HIE files in this compiler's format for a Hadrian package, for
# weeder (dead-code pass 2). CMDFILE holds one Hadrian compile command of
# the package, as `hadrian/build -VV` prints it for an object (delete the
# object and build it again to get one); every module of SRCDIR (and of
# GENDIR, the generated modules, when given) is typechecked one-shot with
# that command's compiler and flags, -fno-code and -fwrite-ide-info, against
# the interfaces the build left in its -outputdir, which -fno-code does not
# write. HIE files go to OUT/hie, a log per module to OUT/log.
#
#   ruby tools/dead/hie.rb CMDFILE OUT SRCDIR [GENDIR] [JOBS]
require 'shellwords'
require 'open3'
require 'fileutils'

cmdfile, out, srcdir, gendir, jobs = ARGV
abort 'usage: hie.rb CMDFILE OUT SRCDIR [GENDIR] [JOBS]' unless srcdir
jobs = (jobs || 20).to_i
FileUtils.mkdir_p(File.join(out, 'hie'))
FileUtils.mkdir_p(File.join(out, 'log'))

# Hadrian prints a flag and its argument quoted together ('-package-db X').
args = Shellwords.split(File.read(cmdfile).strip).flat_map do |a|
  a.match?(/\A-[\w-]+ \S/) ? a.split(' ', 2) : [a]
end
ghc = args.shift
flags = []
until args.empty?
  a = args.shift
  case a
  when '-dynamic-too', '-haddock' then next
  when '-o' then args.shift
  when /\A-O/ then next
  when /\.hs\z/ then next # the source file
  else flags << a
  end
end
flags += ['-fno-code', '-fwrite-ide-info', '-hiedir', File.join(out, 'hie')]
File.write(File.join(out, 'flags.txt'), flags.join("\n") + "\n")

files = Dir.glob(File.join(srcdir, '**', '*.{hs,hs-boot}'))
files += Dir.glob(File.join(gendir, '**', '*.hs')) if gendir && !gendir.empty?
queue = Queue.new
files.sort.each { |f| queue << f }
results = Queue.new
jobs.times.map do
  Thread.new do
    loop do
      f = (queue.pop(true) rescue nil)
      break unless f
      t = Time.now
      o, e, s = Open3.capture3(ghc, *flags, f)
      File.write(File.join(out, 'log', f.tr('/', '_') + '.log'), o + e)
      results << [f, s.exitstatus, (Time.now - t).round]
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
bad = rows.select { |_, st, _| st != 0 }
puts "#{rows.size} modules, #{bad.size} failed, #{rows.sum { |r| r[2] }} s total"
bad.sort.each { |f, st, secs| puts "  #{f}: exit #{st}, #{secs} s" }
