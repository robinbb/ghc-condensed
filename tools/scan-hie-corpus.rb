#!/usr/bin/env ruby
# frozen_string_literal: true
# Typecheck every component of the corpus (the main plan and the libtests,
# cabal and purescript projects of the given dist) through
# external-packages/typecheck.rb with -Wx-partial forced and HIE files
# written (-fwrite-ide-info; they land in the tool's output directory
# _build-work/typecheck/<project>-<spec>/ beside output.txt, since the
# tool's -outputdir comes last), and list the x-partial sites per
# component. Writes _build-work/scan-hie/corpus/components-KIND.tsv:
# project, spec, source directory, status. A component the tool cannot
# typecheck hides its sites; the tier runs find the rest.
#   scan-hie-corpus.rb DIST [JOBS] [lib|test|exe|bench|all]
require 'json'
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dist, jobs, kind = ARGV
abort 'scan-hie-corpus.rb DIST [JOBS] [lib|test|exe|bench|all]' unless dist
jobs = (jobs || 6).to_i
kind ||= 'all'
dist = File.expand_path(dist)
OUT = File.join(ROOT, '_build-work', 'scan-hie', 'corpus')
FileUtils.mkdir_p(OUT)
specs = []
{ '-' => dist, 'libtests' => File.join(dist, 'projects/libtests'), 'cabal' => File.join(dist, 'projects/cabal'),
  'purescript' => File.join(dist, 'projects/purescript') }.each do |project, root|
  plan = JSON.parse(File.read(File.join(root, 'cache', 'plan.json')))
  plan['install-plan'].each do |u|
    next unless u['style'] == 'local' && u['type'] == 'configured'
    comps = u['components'] ? u['components'].keys : [u['component-name']]
    comps.each do |c|
      ok = case kind
           when 'all' then c == 'lib' || c =~ /\A(lib|test|exe|bench):/
           when 'lib' then c == 'lib' || c.start_with?('lib:')
           else c.start_with?("#{kind}:")
           end
      next unless ok
      specs << [project, c == 'lib' ? u['pkg-name'] : "#{u['pkg-name']}:#{c}", u['pkg-src']['path']]
    end
  end
end
specs.uniq!
puts "#{specs.size} components"
queue = Queue.new
specs.each { |s| queue << s }
results = Queue.new
jobs.times.map do
  Thread.new do
    loop do
      s = (queue.pop(true) rescue nil)
      break unless s
      project, spec, src = s
      odir = File.join(ROOT, '_build-work', 'typecheck', "#{project}-#{spec.tr(':', '-')}")
      Dir.glob(File.join(odir, '**', '*.hie')).each { |f| File.delete(f) } if File.directory?(odir)
      t = Time.now
      o, st = Open3.capture2e('ruby', 'external-packages/typecheck.rb', dist, project, spec, '-Wx-partial', '-fwrite-ide-info')
      sites = o.lines.grep(/warning: \[GHC-63394\] \[-Wx-partial/).map { |l| l[/\A(\S+?:\d+:\d+)/, 1] }.compact.uniq
      results << [project, spec, src, st.exitstatus, sites, (Time.now - t).round, o.lines.first.to_s.strip]
    end
  end
end.each(&:join)
rows = []
rows << results.pop until results.empty?
rows.sort_by! { |p, s, _, _, _, _, _| [p, s] }
File.open(File.join(OUT, "components-#{kind}.tsv"), 'w') do |f|
  rows.each { |p, s, src, st, sites, secs, _| f.puts [p, s, src, st, sites.size, secs].join("\t") }
end
hit = rows.select { |r| !r[4].empty? }
puts "#{rows.size} components; #{hit.size} with x-partial sites (#{hit.sum { |r| r[4].size }} warning sites); #{rows.sum { |r| r[5] }} s total"
puts '--- tool failures (non-zero exit, no sites)'
rows.select { |r| r[3] != 0 && r[4].empty? }.each { |p, s, _, _, _, _, first| puts "  #{p} #{s}: #{first}" }
