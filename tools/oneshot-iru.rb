#!/usr/bin/env ruby
# frozen_string_literal: true
# One-shot typecheck of the edited checker modules in dependency order,
# each writing its interface (-fno-code -fwrite-interface) into a private
# copy of the build's interfaces that the next reads: the Stage1 flags
# from the cached command line, the stage0 compiler. What the home-unit
# cheap check cannot see (a DsMessage of the copy against the package's).
require 'shellwords'
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
S = '/tmp/claude-1000/-home-anon-repos-robinbb-ghc-condensed/c9c7574b-bb60-4e65-9776-df418a6fa15a/scratchpad'
Dir.chdir(ROOT)
args = Shellwords.split(File.read('_build-work/pmc-build-compiler.cmd').sub(/\A.*Command line: /, ''))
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
hidir = File.join(S, 'hi-iru')
FileUtils.rm_rf(hidir) if hidir.start_with?(S)
system('rsync', '-a', '--include=*/', '--include=*.hi', '--include=*.hi-boot', '--exclude=*',
       "#{ROOT}/_build-lateccs/stage1/compiler/build/", "#{hidir}/") or abort 'rsync failed'
i = flags.index('-outputdir') or abort 'no -outputdir'
flags[i + 1] = hidir
ARGV.each do |f|
  o, e, s = Open3.capture3(ghc, *flags, '-fno-code', '-fwrite-interface', f)
  puts "#{f}: exit #{s.exitstatus}"
  puts((o + e).lines.reject { |l| l.start_with?('[') }.first(40).join)
  break unless s.success?
end
