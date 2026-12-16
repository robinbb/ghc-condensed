#!/usr/bin/env ruby
# frozen_string_literal: true
# Removes the two corpus dists of old compilers (2026-12-08, before the
# dodgy/duplicate-exports build; the disk is at 98 percent). The current
# dist 285abcd82f8f stays until the new compiler's tier 1 run removes it
# with --clean. Each path is spelt out and checked before removal.
require 'fileutils'
R = '/home/anon/repos/robinbb/ghc-condensed'
targets = %w[45894d83cfd7 080e4bc66625].map do |d|
  p = File.join(R, 'external-packages', 'dist', d)
  abort "not a dist: #{p}" unless File.directory?(p) && d.match?(/\A[0-9a-f]{12}\z/) && %w[build cache logs projects].any? { |c| File.exist?(File.join(p, c)) }
  p
end
targets.each do |p|
  abort "refusing #{p}" unless p.start_with?(R + '/external-packages/dist/') && !p.split('/').include?('..')
  size = `du -sh #{p}`.split.first
  FileUtils.rm_rf(p)
  puts "removed #{size.ljust(6)} #{p.sub(R + '/', '')}"
end
puts `df -h #{R} | tail -1`
