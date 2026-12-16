#!/usr/bin/env ruby
# frozen_string_literal: true
# Build of the partial-list-functions deletion: the incremental build
# (build.log at the root, --keep-going so every failing module shows), then
# the warnings comparison. Run inside nix develop from the repository
# root; logs under _build-work/.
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
       out: File.join(LOG, 'xp-warnings.txt'), err: [:child, :out])
puts "warnings: #{File.readlines(File.join(LOG, 'xp-warnings.txt')).last.to_s.strip}"
exit(ok ? 0 : 1)
