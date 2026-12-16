#!/usr/bin/env ruby
# frozen_string_literal: true
# Round 2 of the missing-fields build-and-test: the four testsuite
# tests the full run failed (pragma001/002 with a new canary warning,
# TH_spliceViewPat's quoters filled, WerrorFail2 retargeted), then
# shakespeare alone in the corpus (its test module's `error` import
# moved under the CPP branch that uses it). Run inside nix develop from
# the repository root; logs under _build-work/.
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
step('testsuite', File.join(LOG, 'mf2-test.log'), *test,
     '--only=pragma001 pragma002 TH_spliceViewPat WerrorFail2',
     '--summary=_build-work/mf2-test-summary.txt')
step('shakespeare', File.join(LOG, 'mf2-shakespeare.log'), 'ruby', 'external-packages/check.rb',
     '--tier', '1', '--only', 'shakespeare', '--build-root', '_build-lateccs')
