#!/usr/bin/env ruby
# frozen_string_literal: true
# After the round's build step (run-pmc.log's "build:" line): snapshot the
# new compiler as newghc, refresh the hi-new interface snapshot from the
# build, and run the differential test (asm-diff.rb) against the committed
# compiler snapshotted as headghc; the comparison goes to
# _build-work/asm-diff-copt.log.
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
S = '/tmp/claude-1000/-home-anon-repos-robinbb-ghc-condensed/c9c7574b-bb60-4e65-9776-df418a6fa15a/scratchpad'
Dir.chdir(ROOT)
log = '_build-work/run-pmc.log'
m = nil
loop do
  m = File.exist?(log) && File.read(log).match(/^build: (\d+) s, exit (\d)/)
  break if m
  sleep 30
end
abort "build failed: #{m[0]}" unless m[2] == '0'
puts "build done in #{m[1]} s"
lib = Dir.glob('_build-lateccs/stage1/lib/x86_64-linux-ghc-*/libHSghc-*.so').first or abort 'no libHSghc'
snap = File.join(S, 'newghc')
FileUtils.mkdir_p(snap)
FileUtils.cp('_build-lateccs/stage1/bin/ghc', File.join(snap, 'ghc'))
FileUtils.cp(lib, File.join(snap, File.basename(lib)))
same = FileUtils.compare_file(File.join(snap, File.basename(lib)), File.join(S, 'headghc', File.basename(lib)))
puts "new snapshot: libHSghc #{same ? 'IDENTICAL to headghc (wrong)' : 'differs from headghc'}"
abort 'snapshot identical' if same
system('rsync', '-a', '--include=*/', '--include=*.hi', '--include=*.hi-boot', '--exclude=*',
       '_build-lateccs/stage1/compiler/build/', "#{File.join(S, 'hi-new')}/") or abort 'rsync failed'
%w[old new].each do |side|
  system('ruby', 'tools/asm-diff.rb', side, out: "_build-work/asm-diff-#{side}.log", err: [:child, :out]) or abort "#{side} side failed"
  puts File.read("_build-work/asm-diff-#{side}.log").lines.first.to_s
end
system('ruby', 'tools/asm-diff.rb', 'compare', out: '_build-work/asm-diff-copt.log', err: [:child, :out])
puts File.read('_build-work/asm-diff-copt.log').lines.reject { |l| l.start_with?('Files ') }.join
