#!/usr/bin/env ruby
# frozen_string_literal: true
# Removes the warm corpus dist of the do-bind compiler (2026-12-13), so
# that the tiers run on a fresh dist for the timings the record compares;
# the previous compiler's dist goes through `check.rb --clean` on the
# tier 1 run. The path is spelt out and checked before removal.
require 'fileutils'
R = '/home/anon/repos/robinbb/ghc-condensed'
d = '18813479e9e9'
p = File.join(R, 'external-packages', 'dist', d)
abort "not a dist: #{p}" unless File.directory?(p) && d.match?(/\A[0-9a-f]{12}\z/) && %w[build cache logs projects].any? { |c| File.exist?(File.join(p, c)) }
abort "refusing #{p}" unless p.start_with?(R + '/external-packages/dist/') && !p.split('/').include?('..')
size = `du -sh #{p}`.split.first
FileUtils.rm_rf(p)
puts "removed #{size.ljust(6)} #{p.sub(R + '/', '')}"
puts `df -h #{R} | tail -1`
