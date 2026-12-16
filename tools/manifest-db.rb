#!/usr/bin/env ruby
# frozen_string_literal: true
# The manifest's `patched` field for the do-bind removal: for every corpus
# package whose files the rewrite (rewrite-db.rb, fix-db-imports.rb) or
# the strip touched, a "Later hunk" sentence with the counts, appended to
# the entry's folded `patched` text (or a new field at the entry's end),
# greedy-wrapped at 76 with the field's four-space indent. A package built
# from the tree is skipped. Site files come from the rewriter's logs, the
# stripped files from git against the site files.
#   manifest-db.rb REWRITE_LOG... [--dry]
require 'yaml'
require 'set'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dry = ARGV.delete('--dry')
MANIFEST = 'external-packages/manifest.yaml'
pkgs = YAML.load_file(MANIFEST)['packages'].select { |e| e['path'] }

# a private copy with no entry of its own is noted under the project root
# that carried its earlier notes (hpc-bin for libtests; Cabal-tests, which
# uses tree-diff, for cabal)
ORPHAN_ROOT = { ['parsers', 'libtests'] => 'hpc-bin', ['parsers', 'cabal'] => 'Cabal-tests' }.freeze

def entry_for(pkgs, rel)
  own = pkgs.select { |x| rel.start_with?(x['path'] + '/') }.max_by { |x| x['path'].size }
  return [own, nil] if own
  if (m = rel.match(%r{\Aprojects/([^/]+)/vendored/([^/]+)-[0-9][^/]*/}))
    e = pkgs.find { |x| x['name'] == m[2] && !x['project'] } || pkgs.find { |x| x['name'] == m[2] }
    if e.nil? && (root = ORPHAN_ROOT[[m[2], m[1]]])
      return [pkgs.find { |x| x['name'] == root }, :orphan, rel[%r{vendored/([^/]+)/}, 1]]
    end
    return [e, m[1]]
  end
  e = pkgs.select { |x| rel.start_with?(x['path'] + '/') }.max_by { |x| x['path'].size }
  [e, nil]
end

info = Hash.new { |h, k| h[k] = { sites: 0, mods: Set.new, copies: Set.new, cabal: Set.new, pragmas: Set.new, strip_copies: Set.new, orphans: Set.new } }
ARGV.flat_map { |f| File.readlines(f) }.grep(/\A[A-Za-z_][^ ]*\.(hs|hsc|h):\d+:\d+$/).each do |l|
  rel = l.chomp.sub(/:\d+:\d+\z/, '')
  next unless rel.start_with?('external-packages/')
  rel = rel.sub('external-packages/', '')
  e, copy = entry_for(pkgs, rel)
  abort "no entry for #{rel}" unless e
  next if e['source'] && e['source']['tree']
  i = info[e['name']]
  i[:sites] += 1
  i[:mods] << rel
  i[:copies] << copy if copy
end
site_files = info.values.flat_map { |i| i[:mods].to_a }.to_set
`git diff --name-only -- external-packages`.split("\n").each do |p|
  rel = p.sub('external-packages/', '')
  next if site_files.include?(rel) || rel == 'manifest.yaml' || rel.include?('/haddock-library-tests/')
  next if rel.start_with?('lib/') || rel !~ %r{/}
  e, copy, orphan = entry_for(pkgs, rel)
  abort "no entry for stripped #{rel}" unless e
  if copy == :orphan
    info[e['name']][:orphans] << orphan
    next
  end
  next if e['source'] && e['source']['tree']
  i = info[e['name']]
  if rel.end_with?('.cabal')
    i[:cabal] << rel
  else
    i[:pragmas] << rel
  end
  i[:strip_copies] << copy if copy
end

def plural(n, word) = "#{n} #{word}#{n == 1 ? '' : 's'}"
def wrap(text, indent = 4, width = 76)
  out = []
  line = +''
  text.split.each do |w|
    if line.empty? then line = w
    elsif indent + line.size + 1 + w.size <= width then line << ' ' << w
    else out << line; line = w.dup
    end
  end
  out << line unless line.empty?
  out.map { |l| (' ' * indent) + l }
end

lines = File.readlines(MANIFEST)
info.sort.each do |name, i|
  parts = []
  if i[:sites].positive?
    parts << "a do statement that discards a value is an error in this compiler, so #{plural(i[:sites], 'such statement')} in #{plural(i[:mods].size, 'module')} bind#{i[:sites] == 1 ? 's' : ''} the result to a wildcard (_ <- e), with (>>=) imported or a redundant (>>) item dropped where the rewrite needs it"
  end
  unless i[:cabal].empty?
    parts << "the cabal file#{i[:cabal].size == 1 ? ' loses' : 's lose'} -Wno-unused-do-bind, a flag this compiler lacks"
  end
  unless i[:pragmas].empty?
    parts << "#{plural(i[:pragmas].size, 'module')} lose#{i[:pragmas].size == 1 ? 's' : ''} the -Wno-unused-do-bind pragma"
  end
  i[:orphans].to_a.sort.each { |o| parts << "the private #{o} copy's cabal file loses -Wno-unused-do-bind, a flag this compiler lacks" }
  copies = (i[:copies] | i[:strip_copies]).to_a.sort
  parts << "the #{copies.join(', ')} #{copies.size == 1 ? 'copy carries' : 'copies carry'} the same edit" unless copies.empty?
  sentence = 'Later hunk: ' + parts.join('; ') + '.'
  start = lines.index { |l| l == "- name: #{name}\n" } or abort "entry #{name} not found"
  stop = ((start + 1)...lines.size).find { |k| lines[k].start_with?('- name: ') } || lines.size
  pat = (start...stop).find { |k| lines[k] =~ /\A  patched: >-\s*\z/ }
  if pat
    k = pat + 1
    k += 1 while k < stop && lines[k].start_with?('    ')
    lines.insert(k, *wrap(sentence).map { |l| l + "\n" })
  else
    k = stop
    k -= 1 while k > start && lines[k - 1].strip.empty?
    lines.insert(k, "  patched: >-\n", *wrap(sentence).map { |l| l + "\n" })
  end
  puts "#{name}: #{sentence}"
end
File.write(MANIFEST, lines.join) unless dry
puts "#{info.size} entries #{dry ? 'would be' : ''} updated"
