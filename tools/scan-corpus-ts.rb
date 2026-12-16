#!/usr/bin/env ruby
# frozen_string_literal: true
# Adapted from scan-corpus-rw.rb for -Wtrustworthy-safe (2026-12-13): the
# Trustworthy modules inferred safe, which warn once the flag is in -Wdefault.
# Typecheck every component of the corpus (the main plan and the libtests,
# cabal and purescript projects of the given dist) through
# external-packages/typecheck.rb with -Wtrustworthy-safe forced (a -Wno-
# pragma is dropped through a copy by the tool), and list the sites per
# component, the Trustworthy modules inferred safe: the
# sites of the two flags before their deletion, from the dist's own
# compiler. The scan is a first pass: a component the tool cannot
# typecheck hides its sites, and the tier runs find the rest.
#   scan-corpus-ts.rb DIST [JOBS] [lib|test|exe|bench]
require 'json'
require 'open3'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dist, jobs, kind = ARGV
abort 'scan-corpus-ts.rb DIST [JOBS] [lib|test|exe|bench]' unless dist
jobs = (jobs || 6).to_i
kind ||= 'lib'
dist = File.expand_path(dist)
FLAGS = %w[-Wtrustworthy-safe].freeze
SITE = /warning: \[GHC-(19244)\] \[-Wtrustworthy-safe/
specs = []
{ '-' => dist, 'libtests' => File.join(dist, 'projects/libtests'), 'cabal' => File.join(dist, 'projects/cabal'),
  'purescript' => File.join(dist, 'projects/purescript') }.each do |project, root|
  plan = JSON.parse(File.read(File.join(root, 'cache', 'plan.json')))
  plan['install-plan'].each do |u|
    next unless u['style'] == 'local' && u['type'] == 'configured'
    comps = u['components'] ? u['components'].keys : [u['component-name']]
    comps.each do |c|
      ok = case kind
           when 'lib' then c == 'lib' || c.start_with?('lib:')
           else c.start_with?("#{kind}:")
           end
      next unless ok
      specs << [project, c == 'lib' ? u['pkg-name'] : "#{u['pkg-name']}:#{c}"]
    end
  end
end
specs.uniq!
puts "#{specs.size} #{kind} components"
queue = Queue.new
specs.each { |s| queue << s }
results = Queue.new
jobs.times.map do
  Thread.new do
    loop do
      s = (queue.pop(true) rescue nil)
      break unless s
      project, spec = s
      o, st = Open3.capture2e('ruby', 'external-packages/typecheck.rb', dist, project, spec, *FLAGS)
      sites = o.lines.grep(SITE).map { |l| "#{l[/\A(\S+?:\d+:\d+)/, 1]} #{l[/GHC-(\d+)/, 1]}" }.uniq
      errors = o.lines.grep(/: error: \[GHC-(\d+)\]/).map { |l| l[/\[GHC-(\d+)\]/, 1] }.tally
      results << [project, spec, st.exitstatus, sites, errors, o.lines.first.to_s.strip]
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
rows.sort_by! { |p, s, _, _, _, _| [p, s] }
hit = rows.select { |_, _, _, sites, _, _| !sites.empty? }
puts "#{rows.size} components; #{hit.size} with trustworthy-safe sites (#{hit.sum { |r| r[3].size }} sites)"
puts '--- sites'
hit.each { |p, s, _, sites, _, _| puts "  #{p} #{s}:"; sites.each { |x| puts "    #{x}" } }
puts '--- errors (code x count)'
rows.select { |_, _, _, _, errors, _| !errors.empty? }.each { |p, s, _, _, errors, _| puts "  #{p} #{s}: #{errors.map { |c, n| "#{c}x#{n}" }.join(' ')}" }
puts '--- tool failures'
rows.select { |_, _, st, sites, errors, _| st != 0 && sites.empty? && errors.empty? }.each { |p, s, _, _, _, first| puts "  #{p} #{s}: #{first}" }
