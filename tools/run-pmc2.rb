#!/usr/bin/env ruby
# frozen_string_literal: true
# After round 3's fixes: accept pmcOrPats's shifted positions (read: the
# same diagnostics two lines up), then the corpus again on the warm dist:
# tier 1 for ShellCheck alone, tiers 2 and 3 in full (texmath and
# purescript, and the packages they blocked). Inside nix develop from the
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
test = HB[0..0] + ['test'] + HB[1..] + ['--skip-test=mostly-static']
step('accept pmcOrPats', File.join(LOG, 'pmc-accept.log'), *test, '--test-accept', '--only=pmcOrPats',
     '--summary=_build-lateccs/testsuite_summary4.txt')
step('rerun pmcOrPats', File.join(LOG, 'pmc-accept-rerun.log'), *test, '--only=pmcOrPats',
     '--summary=_build-lateccs/testsuite_summary5.txt')
CHECK = %w[ruby external-packages/check.rb --build-root _build-lateccs].freeze
step('tier 1 ShellCheck', File.join(LOG, 'pmc2-tier1.log'), *CHECK, '--tier', '1', '--only', 'ShellCheck')
step('tier 2', File.join(LOG, 'pmc2-tier2.log'), *CHECK, '--tier', '2')
step('tier 3', File.join(LOG, 'pmc2-tier3.log'), *CHECK, '--tier', '3')
puts "dists now: #{Dir.children('external-packages/dist').sort.join(' ')}"
