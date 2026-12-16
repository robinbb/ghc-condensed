#!/usr/bin/env ruby
# frozen_string_literal: true
# Round 2 of the missing-methods build-and-test, after the sites the
# first run showed were filled (five under a -w pragma, two files the
# sweep could not typecheck alone, two haddock html fixtures, th-orphans's
# spliced Quasi instances, weeder's Num fixtures): the corpus packages
# that failed or were blocked, rerun on the warm dist; an accept run of
# the four expectations the compiler now orders or truncates (read
# first); then the rerun of every test of the first run's failure list.
# Run inside nix develop from the repository root; logs under _build-work/.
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

step('tier 1 rerun', File.join(LOG, 'mm2-tier1.log'), 'ruby', 'external-packages/check.rb', '--tier', '1',
     '--only', 'th-orphans,weeder,haskell-src-meta', '--build-root', '_build-lateccs')
step('tier 2 rerun', File.join(LOG, 'mm2-tier2.log'), 'ruby', 'external-packages/check.rb', '--tier', '2',
     '--only', 'jmacro,happstack-jmacro', '--build-root', '_build-lateccs')
HB = %w[hadrian/build -j --flavour=default+late_ccs --build-root=_build-lateccs].freeze
test = HB[0..0] + ['test'] + HB[1..] + ['--skip-test=mostly-static']
step('accept', File.join(LOG, 'mm2-accept.log'), *test, '--test-accept',
     '--only=ghci050 T13784 T12387 T10598_fail3', '--summary=_build-work/mm2-accept-summary.txt')
step('rerun', File.join(LOG, 'mm2-test.log'), *test,
     '--only=T10598_fail3 T12387 T13784 T14094 T2985 T4524 T4969 T5462Yes2 T8848 exceptionsrun001 ghci050 haddockHtmlTest scc-prof-overloaded-calls002 tc200 tc217 tso_and_stack_closures',
     '--summary=_build-work/mm2-test-summary.txt')
