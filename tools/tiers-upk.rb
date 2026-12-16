#!/usr/bin/env ruby
# frozen_string_literal: true
# Corpus tiers 1 to 3 on the fresh dist of the new compiler, one after
# the other, build and tests, with the wall time of each; logs beside
# the build root.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
LOG = File.join(ROOT, '_build-work')
Dir.chdir(ROOT)
def tier(n, log)
  t0 = Time.now
  ok = system('ruby', 'external-packages/check.rb', '--tier', n.to_s, '--build-root', '_build-lateccs', out: log, err: [:child, :out])
  File.open(log, 'a') { |f| f.puts "exit #{ok ? 0 : 1}; started #{t0.strftime('%T')} ended #{Time.now.strftime('%T')} (#{(Time.now - t0).round} s)" }
  puts "tier #{n}: #{(Time.now - t0).round} s, exit #{ok ? 0 : 1}"
end
[1, 2, 3].each { |n| tier(n, File.join(LOG, "upk-tier#{n}.log")) }
puts "dists now: #{Dir.children('external-packages/dist').sort.join(' ')}"
