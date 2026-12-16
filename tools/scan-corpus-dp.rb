#!/usr/bin/env ruby
# frozen_string_literal: true
# Typecheck every component of the corpus (the main plan and the libtests,
# cabal and purescript projects of the given dist) through
# external-packages/typecheck.rb with the dead-pragma warning set forced (-Winline-rule-shadowing, -Wrule-lhs-equalities, -Wuseless-specialisations, -Wunusable-unpack-pragmas, -Wredundant-strictness-flags) (a -Wno-
# pragma or cabal option is overridden by the tool), and list the sites
# per component: the sites of the flags before their deletion, from the
# dist's own compiler. The scan is a
# first pass: a component the tool cannot typecheck hides its sites, and
# the tier runs find the rest.
#   scan-corpus-dp.rb DIST [JOBS] [lib|test|exe|bench|all]
require 'json'
require 'open3'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dist, jobs, kind = ARGV
abort 'scan-corpus-dp.rb DIST [JOBS] [lib|test|exe|bench|all]' unless dist
jobs = (jobs || 6).to_i
kind ||= 'lib'
dist = File.expand_path(dist)
FLAGS = %w[-Winline-rule-shadowing -Wrule-lhs-equalities -Wuseless-specialisations -Wunusable-unpack-pragmas -Wredundant-strictness-flags].freeze
SITE = /(?:warning|error): \[GHC-(95396|87502|53522|93315|38524|66582|40091|55666|71444)\] \[-W(?:inline-rule-shadowing|rule-lhs-equalities|useless-specialisations|unusable-unpack-pragmas|redundant-strictness-flags)\]/
specs = []
{ '-' => dist, 'libtests' => File.join(dist, 'projects/libtests'), 'cabal' => File.join(dist, 'projects/cabal'),
  'purescript' => File.join(dist, 'projects/purescript') }.each do |project, root|
  plan = JSON.parse(File.read(File.join(root, 'cache', 'plan.json')))
  plan['install-plan'].each do |u|
    next unless u['style'] == 'local' && u['type'] == 'configured'
    comps = u['components'] ? u['components'].keys : [u['component-name']]
    comps.each do |c|
      ok = case kind
           when 'all' then true
           when 'lib' then c == 'lib' || c.start_with?('lib:')
           else c.start_with?("#{kind}:")
           end
      next unless ok
      next if c == 'setup'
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
      sites = o.lines.grep(SITE).map { |l| "#{l[/\A(\S+?:(?:\d+:\d+|\(\d+,\d+\)-\(\d+,\d+\)))/, 1]} #{l[/GHC-(\d+)/, 1]}" }.uniq
      errors = o.lines.grep(/: error: \[GHC-(\d+)\]/).reject { |l| l =~ SITE }.map { |l| l[/\[GHC-(\d+)\]/, 1] }.tally
      results << [project, spec, st.exitstatus, sites, errors, o.lines.first.to_s.strip]
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
rows.sort_by! { |p, s, _, _, _, _| [p, s] }
hit = rows.select { |_, _, _, sites, _, _| !sites.empty? }
puts "#{rows.size} components; #{hit.size} with unused-type-pattern sites (#{hit.sum { |r| r[3].size }} sites)"
puts '--- sites'
hit.each { |p, s, _, sites, _, _| puts "  #{p} #{s}:"; sites.each { |x| puts "    #{x}" } }
puts '--- errors (code x count)'
rows.select { |_, _, _, _, errors, _| !errors.empty? }.each { |p, s, _, _, errors, _| puts "  #{p} #{s}: #{errors.map { |c, n| "#{c}x#{n}" }.join(' ')}" }
puts '--- tool failures'
rows.select { |_, _, st, sites, errors, _| st != 0 && sites.empty? && errors.empty? }.each { |p, s, _, _, _, first| puts "  #{p} #{s}: #{first}" }
