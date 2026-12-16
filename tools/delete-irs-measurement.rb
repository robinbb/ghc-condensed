#!/usr/bin/env ruby
# frozen_string_literal: true
# Removes the incomplete-record-selectors measurement's three directories
# (2026-12-09, at the user's word): the corpus dist of the wrapper
# compiler, the wrapper root and the per-invocation logs. Each path is
# spelt out and checked before removal.
require 'fileutils'
R = '/home/anon/repos/robinbb/ghc-condensed'
dist = File.join(R, 'external-packages', 'dist', '3308be6a3941')
abort "not a dist: #{dist}" unless File.directory?(dist) && %w[build cache logs projects].all? { |c| File.exist?(File.join(dist, c)) }
wrap = File.join(R, '_build-wrap-irs')
abort "not the wrapper root: #{wrap}" unless File.file?(File.join(wrap, 'stage1', 'bin', 'ghc')) && File.read(File.join(wrap, 'stage1', 'bin', 'ghc')).include?('make-wrap-root-irs.rb')
logs = File.join(R, '_build-work', 'irs-logs')
abort "not the log dir: #{logs}" unless File.directory?(logs) && Dir.children(logs).all? { |f| f.end_with?('.log') }
[dist, wrap, logs].each do |p|
  abort "refusing #{p}" unless p.start_with?(R + '/') && !p.split('/').include?('..')
  size = `du -sh #{p}`.split.first
  FileUtils.rm_rf(p)
  puts "removed #{size.ljust(6)} #{p.sub(R + '/', '')}"
end
puts `df -h #{R} | tail -1`
