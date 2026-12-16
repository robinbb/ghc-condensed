#!/usr/bin/env ruby
# frozen_string_literal: true
# HEAD's compiler for the differential tests: the compiler directory's
# changes are parked in a stash, the compiler rebuilt in the live root
# (_build-work/build-head.log), its binary and libHSghc copied to the
# scratchpad as headghc, and the stash popped whatever happened. Run
# inside nix develop. A second build afterwards brings the root back to
# the tree.
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
S = '/tmp/claude-1000/-home-anon-repos-robinbb-ghc-condensed/c9c7574b-bb60-4e65-9776-df418a6fa15a/scratchpad'
Dir.chdir(ROOT)
MSG = 'pmc: compiler changes parked for the HEAD compiler build'
abort 'a stash with this message exists already' if `git stash list`.include?(MSG)
n = `git status --short compiler`.lines.size
abort "expected 13 changed compiler files, found #{n}" unless n == 13
system('git', 'stash', 'push', '-m', MSG, '--', 'compiler') or abort 'stash failed'
abort 'compiler/ not clean after the stash' unless `git status --short compiler`.strip.empty?
puts 'stashed the compiler changes'
begin
  t0 = Time.now
  ok = system('hadrian/build', '-j', '--flavour=default+late_ccs', '--build-root=_build-lateccs',
              out: '_build-work/build-head.log', err: [:child, :out])
  puts "build: #{(Time.now - t0).round} s, exit #{ok ? 0 : 1}"
  if ok
    snap = File.join(S, 'headghc')
    FileUtils.mkdir_p(snap)
    lib = Dir.glob('_build-lateccs/stage1/lib/x86_64-linux-ghc-*/libHSghc-*.so').first or abort 'no libHSghc'
    FileUtils.cp('_build-lateccs/stage1/bin/ghc', File.join(snap, 'ghc'))
    FileUtils.cp(lib, File.join(snap, File.basename(lib)))
    same = FileUtils.compare_file(File.join(snap, File.basename(lib)), File.join(S, 'newghc', File.basename(lib)))
    puts "snapshot #{snap}: libHSghc #{same ? 'IDENTICAL to the new one (wrong)' : 'differs from the new one'}"
  end
ensure
  popped = system('git', 'stash', 'pop')
  puts "stash pop: #{popped ? 'ok' : 'FAILED'}; #{`git status --short compiler`.lines.size} changed compiler files"
end
