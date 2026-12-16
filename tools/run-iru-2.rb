#!/usr/bin/env ruby
# frozen_string_literal: true
# After the first round's three testsuite failures were fixed: accept
# overloadedrecfldsfail06b's moved warning position (read: the same
# diagnostic at the update's new column), then rerun the three tests.
# Inside nix develop from the repository root; logs under _build-work/.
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
step('accept 06b', File.join(LOG, 'iru-accept.log'), *test, '--test-accept', '--only=overloadedrecfldsfail06b',
     '--summary=_build-lateccs/testsuite_summary2.txt')
step('rerun three', File.join(LOG, 'iru-test2.log'), *test, '--only=T11985 T22125 overloadedrecfldsfail06b',
     '--summary=_build-lateccs/testsuite_summary3.txt')
