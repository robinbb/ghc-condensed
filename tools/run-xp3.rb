#!/usr/bin/env ruby
# frozen_string_literal: true
# After the fixes: accept the expectations of the tests whose diffs are the
# expected kinds (new positions, the length example, the program's own
# rewritten text, profiles, uniques), rerun them plain, then corpus tiers 1
# to 3 on a fresh dist. Run inside nix develop from the repository root.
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
TESTS = 'T21605c T26255b json_warn T23740g mod134 T22513g T7148a T23176 annfail07 T18263 T16980 T18045 cgrun025 prof-doc-last T680 T20341'
test = HB[0..0] + ['test'] + HB[1..] + ['--skip-test=mostly-static']
step('accept', File.join(LOG, 'xp-accept.log'), *test, '--test-accept', "--only=#{TESTS}", '--summary=_build-lateccs/testsuite_summary3.txt')
step('rerun', File.join(LOG, 'xp-test3.log'), *test, "--only=#{TESTS}", '--summary=_build-lateccs/testsuite_summary4.txt')
[1, 2, 3].each do |n|
  extra = n == 1 ? ['--clean'] : []
  step("tier #{n}", File.join(LOG, "xp-tier#{n}.log"), 'ruby', 'external-packages/check.rb', '--tier', n.to_s, *extra,
       '--build-root', '_build-lateccs')
end
puts "dists now: #{Dir.children('external-packages/dist').sort.join(' ')}"
