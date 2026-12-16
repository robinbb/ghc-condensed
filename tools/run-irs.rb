#!/usr/bin/env ruby
# frozen_string_literal: true
# Build-and-test of the incomplete-record-selectors deletion: the incremental build
# (build.log at the root, --keep-going so every failing module shows),
# the warnings comparison, the hand check on the new compiler, the full
# testsuite, then corpus tiers 1 to 3 on a fresh dist (tier 1 with
# --clean, dropping the previous dist). Run inside nix develop from the
# repository root; logs under _build-work/.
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

HB = %w[hadrian/build -j --flavour=default+late_ccs --build-root=_build-lateccs].freeze
ok = step('build', 'build.log', *HB, '--keep-going')
system('ruby', 'build-warnings/warnings.rb', 'compare', 'build-warnings/baseline.txt', 'build.log',
       out: File.join(LOG, 'irs-warnings.txt'), err: [:child, :out])
puts "warnings: #{File.readlines(File.join(LOG, 'irs-warnings.txt')).last.to_s.strip}"
unless ok
  puts 'build failed; stopping'
  exit 1
end
step('hand check', File.join(LOG, 'hand-irs', 'run.log'), 'ruby', File.join(LOG, 'hand-irs', 'run.rb'))
test = HB[0..0] + ['test'] + HB[1..] + ['--skip-test=mostly-static']
step('testsuite', File.join(LOG, 'irs-test.log'), *test, '--summary=_build-lateccs/testsuite_summary.txt')
[1, 2, 3].each do |n|
  extra = n == 1 ? ['--clean'] : []
  step("tier #{n}", File.join(LOG, "irs-tier#{n}.log"), 'ruby', 'external-packages/check.rb', '--tier', n.to_s, *extra,
       '--build-root', '_build-lateccs')
end
puts "dists now: #{Dir.children('external-packages/dist').sort.join(' ')}"
puts `df -h #{ROOT} | tail -1`
