#!/usr/bin/env ruby
# frozen_string_literal: true
#
# The corpus components scan-corpus-ns.rb listed with sites, typechecked
# again through external-packages/typecheck.rb with HIE files written; their
# dumps and sites with absolute paths (a mirror path is mapped back by
# mirror-map.rb).
#
#   corpus-hie.rb SCAN-OUTPUT DIST HIE-NAMES DUMP SITES JOBS
require 'json'
require 'open3'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
scan, dist, hn, dump, sites_out, jobs = ARGV
dist = File.expand_path(dist)
comps = []
File.foreach(scan) do |l|
  break if l.start_with?('--- errors')
  comps << [$1, $2] if l.chomp =~ /\A  (\S+) (\S+):\z/
end
srcs = {}
{ '-' => dist, 'libtests' => File.join(dist, 'projects/libtests'), 'cabal' => File.join(dist, 'projects/cabal'),
  'purescript' => File.join(dist, 'projects/purescript') }.each do |project, root|
  JSON.parse(File.read(File.join(root, 'cache', 'plan.json')))['install-plan'].each do |u|
    next unless u['style'] == 'local' && u['type'] == 'configured'
    (u['components'] ? u['components'].keys : [u['component-name']]).each do |c|
      srcs[[project, c == 'lib' ? u['pkg-name'] : "#{u['pkg-name']}:#{c}"]] = u['pkg-src']['path']
    end
  end
end
q = Queue.new
comps.each { |c| q << c }
res = Queue.new
jobs.to_i.times.map do
  Thread.new do
    loop do
      c = (q.pop(true) rescue nil)
      break unless c
      project, spec = c
      odir = File.join(ROOT, '_build-work', 'typecheck', "#{project}-#{spec.tr(':', '-')}")
      Dir.glob(File.join(odir, '**', '*.hie')).each { |f| File.delete(f) } if File.directory?(odir)
      Open3.capture2e('timeout', '900', 'ruby', 'external-packages/typecheck.rb', dist, project, spec, '-Wname-shadowing', '-fwrite-ide-info')
      res << [project, spec, odir, srcs[c]]
    end
  end
end.each(&:join)
File.open(dump, 'w') do |d|
  File.open(sites_out, 'w') do |so|
    until res.empty?
      project, spec, odir, src = res.pop
      unless src
        warn "no source for #{project} #{spec}"
        next
      end
      hies = Dir.glob(File.join(odir, '**', '*.hie'))
      unless hies.empty?
        o, _ = Open3.capture2(hn, *hies)
        o.each_line do |l|
          a = l.chomp.split("\t", -1)
          next unless a.size == 10
          a[1] = File.expand_path(a[1], src)
          a[9] = File.expand_path(a[9], src)
          d.puts a.join("\t")
        end
      end
      s, _ = Open3.capture2('ruby', 'tools/hie-rename/sites.rb', src, File.join(odir, 'output.txt'))
      so.write s
    end
  end
end
