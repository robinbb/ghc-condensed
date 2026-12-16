#!/usr/bin/env ruby
# frozen_string_literal: true
# The unused-package diagnostics of a corpus run, per log: for each
# build-tierN.log, build-<project>.log and test-*.log of a dist's logs
# directory, the units reported, with their packages and whether the
# message was a warning or an error. Uses the block reader of
# build-warnings/unused-packages.rb.   scrutinise.rb DIST_LOGS_DIR
R = File.expand_path('..', __dir__)
src = File.read(File.join(R, 'build-warnings', 'unused-packages.rb'))
# the definitions up to the argument handling
eval(src[/\A.*?(?=^logs = ARGV)/m], binding, 'unused-packages.rb')
dir = ARGV[0] or abort 'scrutinise.rb DIST_LOGS_DIR'
total = Hash.new(0)
Dir.glob(File.join(dir, '*.log')).sort.each do |log|
  bs = blocks(log)
  next if bs.empty?
  puts "== #{File.basename(log)}: #{bs.size} block(s)"
  bs.group_by { |b| [b.unit, b.severity] }.each do |(unit, sev), g|
    pk = g.flat_map(&:packages).map(&:first).uniq.sort
    puts "  #{sev.ljust(7)} #{unit}: #{pk.join(' ')}"
    total[sev] += 1
  end
end
puts "units: #{total.map { |k, v| "#{v} with #{k}s" }.join(', ')}"
