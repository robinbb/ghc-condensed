#!/usr/bin/env ruby
# frozen_string_literal: true
# Run mlb-fix.rb over every component the MonoLocalBinds scan listed
# with errors whose typecheck output has a "Relevant bindings" section
# (the others are the tool's own failures): the -Wmissing-local-signatures
# typechecks in parallel, the edits one component at a time.
#   mlb-fix-all.rb DIST SCAN.txt [--dry] [--jobs N] [--log FILE]
require 'open3'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dry = ARGV.delete('--dry')
jobs = (i = ARGV.index('--jobs')) ? ARGV.slice!(i, 2)[1].to_i : 8
log = (i = ARGV.index('--log')) ? ARGV.slice!(i, 2)[1] : File.join(ROOT, '_build-work', 'mlb-fix.log')
dist, scan = ARGV
abort 'mlb-fix-all.rb DIST SCAN.txt [--dry] [--jobs N] [--log FILE]' unless dist && scan
comps = File.read(scan).split("--- sites\n", 2)[1].to_s.split("\n--- ", 2)[0].to_s.lines.map(&:chomp).grep(/\A  (\S+) (\S+):\z/) { [$1, $2] }
NOISE = %w[87110 76037 88464 66111 04214 61689 38856 54721 44360 59692 87543].freeze
comps.select! do |project, spec|
  d = File.join(ROOT, '_build-work', 'typecheck', "#{project}-#{spec.tr(':', '-')}")
  f = File.exist?(File.join(d, 'errors.txt')) ? File.join(d, 'errors.txt') : File.join(d, 'output.txt')
  File.exist?(f) && File.read(f, encoding: 'UTF-8', invalid: :replace).scan(/: error: \[GHC-(\d+)\]/).flatten.any? { |c| !NOISE.include?(c) }
end
puts "#{comps.size} components with local bindings to annotate"
# phase 1: the inferred types, in parallel (mlb-fix.rb --dry runs the typecheck and keeps sigs.txt)
queue = Queue.new
comps.each { |c| queue << c }
jobs.times.map do
  Thread.new do
    loop do
      c = (queue.pop(true) rescue nil)
      break unless c
      Open3.capture2e('ruby', 'tools/mlb-fix.rb', dist, *c, '--dry', '--no-typecheck')
    end
  end
end.each(&:join)
# phase 2: the edits, sequentially, from the kept files
comps.each do |project, spec|
  o, = Open3.capture2e('ruby', 'tools/mlb-fix.rb', dist, project, spec, '--no-typecheck', '--log', log, *(dry ? ['--dry'] : []))
  puts o.lines.last.to_s.chomp
end
