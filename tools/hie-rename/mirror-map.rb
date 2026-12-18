#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Map typecheck.rb mirror paths back to the real source files (the mirror
# keeps every line, the pragma edited in place), for the sites and dump.
#
#   mirror-map.rb DIST SITES DUMP SITES-OUT DUMP-OUT
require 'json'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
dist, sites_in, dump_in, sites_out, dump_out = ARGV
srcs = {}
{ '-' => dist, 'libtests' => File.join(dist, 'projects/libtests'), 'cabal' => File.join(dist, 'projects/cabal'),
  'purescript' => File.join(dist, 'projects/purescript') }.each do |project, root|
  JSON.parse(File.read(File.join(root, 'cache', 'plan.json')))['install-plan'].each do |u|
    next unless u['style'] == 'local' && u['type'] == 'configured'
    (u['components'] ? u['components'].keys : [u['component-name']]).each do |c|
      spec = c == 'lib' ? u['pkg-name'] : "#{u['pkg-name']}:#{c}"
      srcs["#{project}-#{spec.tr(':', '-')}"] = u['pkg-src']['path']
    end
  end
end
memo = {}
map = lambda do |p|
  return p unless p =~ %r{/_build-work/typecheck/([^/]+)/mirror/(.+)\z}
  comp, rel = $1, $2
  memo[p] ||= begin
    src = srcs[comp]
    cands = src ? Dir.glob(File.join(src, '**', rel)).reject { |x| x.include?('/dist-newstyle/') } : []
    cands.size == 1 ? cands[0] : (warn("unmapped #{p}: #{cands.size}"); :none)
  end
  memo[p] == :none ? nil : memo[p]
end
File.open(sites_out, 'w') do |o|
  File.foreach(sites_in) do |l|
    a = l.chomp.split("\t")
    next unless a[0].include?('/mirror/')
    m = map.(a[0]) or next
    next if m =~ /Parser\.hs\z/ && !File.exist?(m.sub(/\.hs\z/, '.y')) && false
    a[0] = m
    o.puts a.join("\t")
  end
end
File.open(dump_out, 'w') do |o|
  File.foreach(dump_in) do |l|
    a = l.chomp.split("\t", -1)
    next unless a[9].to_s.include?('/mirror/')
    m = map.(a[9]) or next
    a[1] = m if a[1].include?('/mirror/')
    a[9] = m
    o.puts a.join("\t")
  end
end
