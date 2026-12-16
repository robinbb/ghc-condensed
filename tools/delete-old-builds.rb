#!/usr/bin/env ruby
# frozen_string_literal: true
# Removes the old build products that fill the disk (2026-12-07, at the
# user's request): every corpus dist (the compiler is being rebuilt, so
# all of them are of old compilers; the measurement dist's logs and
# plan were copied to _build-work/measure-upk first), the 2026-12-03
# measurement build root, and the sweep outputs in the temporary
# directories of the two sessions. Each path is spelt out and checked
# to be a directory of the expected shape before removal.
require 'fileutils'
R = '/home/anon/repos/robinbb/ghc-condensed'
T = '/tmp/claude-1000/-home-anon-repos-robinbb-ghc-condensed'
targets = []
%w[f52b0a98f18c e52b29383730 9a241feace4e 20fefb399121 a76888df6f2e].each do |d|
  p = File.join(R, 'external-packages', 'dist', d)
  abort "not a dist: #{p}" unless File.directory?(p) && d.match?(/\A[0-9a-f]{12}\z/)
  targets << p
end
mb = File.join(R, '_build-measure')
abort "no measurement root at #{mb}" unless File.directory?(mb) && File.directory?(File.join(mb, 'stage1'))
targets << mb
old = File.join(T, '33840418-bc25-4992-8e51-06135a8615b5', 'scratchpad')
new = File.join(T, 'a06fdda5-29dd-4dde-9a71-159af2390c37', 'scratchpad')
Dir.glob(File.join(old, '{sweep-*-out*,cc-*,alex-fixtures}')).each { |p| targets << p if File.directory?(p) }
Dir.glob(File.join(new, '{sweep-up-out*,cc-up*,tests-unused-out,exc,corpus-logs-up*,wrap-upk,trim-test,regen-up2,tagfmt}')).each { |p| targets << p if File.directory?(p) }
targets.each do |p|
  abort "refusing #{p}" unless p.start_with?(R + '/') || p.start_with?(T + '/')
  abort "refusing a path with a dot component: #{p}" if p.split('/').include?('..')
end
targets.each do |p|
  size = `du -sh #{p}`.split.first
  FileUtils.rm_rf(p)
  puts "removed #{size.ljust(6)} #{p.sub(R + '/', '').sub(T + '/', 'tmp:')}"
end
puts `df -h #{R} | tail -1`
