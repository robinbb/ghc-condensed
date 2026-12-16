#!/usr/bin/env ruby
# frozen_string_literal: true
# The build-and-test set for the dodgy/duplicate-exports deletion, one
# step after the other with the wall time of each: the Hadrian build
# (build.log at the root, for the warnings comparison), the warnings
# comparison, the testsuite, then corpus tiers 1 to 3 on a fresh dist
# (tier 1 with --clean, which removes the old compiler's dist first).
# A failed build stops the run; a failed testsuite does not stop the
# tiers. Run inside nix develop from the repository root; logs under
# _build-work/.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
LOG = File.join(ROOT, '_build-work')
Dir.chdir(ROOT)

def step(name, log, *cmd)
  t0 = Time.now
  ok = system(*cmd, out: log, err: [:child, :out])
  secs = (Time.now - t0).round
  File.open(log, 'a') { |f| f.puts "exit #{ok ? 0 : 1}; started #{t0.strftime('%T')} ended #{Time.now.strftime('%T')} (#{secs} s)" }
  puts "#{name}: #{secs} s, exit #{ok ? 0 : 1}"
  $stdout.flush
  ok
end

ok = step('build', 'build.log', 'hadrian/build', '-j', '--flavour=default+late_ccs', '--build-root=_build-lateccs')
system('ruby', 'build-warnings/warnings.rb', 'compare', 'build-warnings/baseline.txt', 'build.log',
       out: File.join(LOG, 'de-warnings.txt'), err: [:child, :out])
puts "warnings: #{File.readlines(File.join(LOG, 'de-warnings.txt')).last.to_s.strip}"
unless ok
  puts 'build failed; stopping'
  exit 1
end
step('testsuite', File.join(LOG, 'de-test.log'), 'hadrian/build', 'test', '-j', '--flavour=default+late_ccs',
     '--build-root=_build-lateccs', '--skip-test=mostly-static', '--summary=_build-lateccs/testsuite_summary.txt')
[1, 2, 3].each do |n|
  extra = n == 1 ? ['--clean'] : []
  step("tier #{n}", File.join(LOG, "de-tier#{n}.log"), 'ruby', 'external-packages/check.rb', '--tier', n.to_s, *extra,
       '--build-root', '_build-lateccs')
end
puts "dists now: #{Dir.children('external-packages/dist').sort.join(' ')}"
puts `df -h #{ROOT} | tail -1`
