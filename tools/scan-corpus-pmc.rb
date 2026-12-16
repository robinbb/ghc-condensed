#!/usr/bin/env ruby
# frozen_string_literal: true
# Typecheck every library of the corpus (the main plan and the libtests,
# cabal and purescript projects of the given dist) with the compiler
# TYPECHECK_GHC names through external-packages/typecheck.rb, at the given
# -fmax-pmcheck-models limit, and list the modules over the limit
# (GHC-61505) per package, plus the packages the tool could not typecheck.
#   scan-corpus-pmc.rb DIST LIMIT [JOBS] [COMPONENTS]
# COMPONENTS is lib (the default), test or exe: the components of that kind.
require 'json'
require 'open3'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dist, limit, jobs, kind = ARGV
abort 'scan-corpus-pmc.rb DIST LIMIT [JOBS] [lib|test|exe]' unless dist && limit
jobs = (jobs || 6).to_i
kind ||= 'lib'
dist = File.expand_path(dist)
ghc = ENV['TYPECHECK_GHC'] || File.join(ROOT, '_build-lateccs/stage0/bin/ghc')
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
puts "#{specs.size} #{kind} components at limit #{limit} with #{ghc}"
queue = Queue.new
specs.each { |s| queue << s }
results = Queue.new
jobs.times.map do
  Thread.new do
    loop do
      s = (queue.pop(true) rescue nil)
      break unless s
      project, spec = s
      o, st = Open3.capture2e({ 'TYPECHECK_GHC' => ghc }, 'ruby', 'external-packages/typecheck.rb', dist, project, spec,
                              "-fmax-pmcheck-models=#{limit}")
      over = o.lines.grep(/error: \[GHC-61505\]/).map { |l| l[/\A(\S+?):\d+:\d+/, 1] }.compact.uniq
      other = o.lines.grep(/: error: \[GHC-(\d+)\]/).map { |l| l[/\[GHC-(\d+)\]/, 1] }.reject { |c| c == '61505' }.tally
      results << [project, spec, st.exitstatus, over, other, o.lines.first.to_s.strip]
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
rows.sort_by! { |p, s, _, _, _, _| [p, s] }
hit = rows.select { |_, _, _, over, _, _| !over.empty? }
puts "#{rows.size} components; #{hit.size} with modules over the limit (#{hit.sum { |r| r[3].size }} modules)"
puts '--- over the limit'
hit.each { |p, s, _, over, _, _| puts "  #{p} #{s}: #{over.join(' ')}" }
puts '--- other errors (first module error codes)'
rows.select { |_, _, _, over, other, _| over.empty? && !other.empty? }.each { |p, s, _, _, other, _| puts "  #{p} #{s}: #{other.map { |c, n| "#{c}x#{n}" }.join(' ')}" }
puts '--- tool failures'
rows.select { |_, _, st, over, other, _| st != 0 && over.empty? && other.empty? }.each { |p, s, _, _, _, first| puts "  #{p} #{s}: #{first}" }
