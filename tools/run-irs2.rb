#!/usr/bin/env ruby
# frozen_string_literal: true
# Reruns after the fixes of the first build-and-test run of the
# incomplete-record-selectors deletion: happstack-server and
# happstack-fastcgi through tier 2, haskeline-tests through tier 1 (its
# log said PASS while cabal exited non-zero), the whole of tier 3 on the
# warm dist (language-javascript blocked hjsmin, yesod-static, git-annex
# and purescript), then ghc-heap's tso_and_stack_closures through the
# testsuite. Run inside nix develop from the repository root; logs under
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

CHECK = %w[ruby external-packages/check.rb --build-root _build-lateccs].freeze
step('tier 2 happstack', File.join(LOG, 'irs2-tier2-happstack.log'), *CHECK, '--tier', '2',
     '--only', 'happstack-server,happstack-fastcgi')
step('tier 1 haskeline', File.join(LOG, 'irs2-tier1-haskeline.log'), *CHECK, '--tier', '1',
     '--only', 'haskeline-tests')
step('tier 3', File.join(LOG, 'irs2-tier3.log'), *CHECK, '--tier', '3')
HB = %w[hadrian/build -j --flavour=default+late_ccs --build-root=_build-lateccs].freeze
test = HB[0..0] + ['test'] + HB[1..] + ['--skip-test=mostly-static']
step('testsuite tso', File.join(LOG, 'irs2-test.log'), *test, '--only=tso_and_stack_closures',
     '--summary=_build-lateccs/testsuite_summary2.txt')
puts "dists now: #{Dir.children('external-packages/dist').sort.join(' ')}"
