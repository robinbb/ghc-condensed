#!/usr/bin/env ruby
# frozen_string_literal: true
# The manifest's `patched` field for the tabs removal (2026-12-14): for
# every corpus package whose files detab.rb expanded, a "Later hunk"
# sentence with the count of tabs and modules,
# appended to the entry's folded `patched` text (or a new field at the
# entry's end), greedy-wrapped at 76 with the field's four-space indent.
# The input is `detab.rb scan` output, `path: count` per file.
#   manifest-tabs.rb SCAN.txt... [--dry]
require 'yaml'
require 'set'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dry = ARGV.delete('--dry')
MANIFEST = 'external-packages/manifest.yaml'
pkgs = YAML.load_file(MANIFEST)['packages'].select { |e| e['path'] }

def entry_for(pkgs, rel)
  own = pkgs.select { |x| rel.start_with?(x['path'] + '/') }.max_by { |x| x['path'].size }
  return [own, nil] if own
  if (m = rel.match(%r{\Aprojects/([^/]+)/vendored/([^/]+)-[0-9][^/]*/}))
    e = pkgs.find { |x| x['name'] == m[2] && !x['project'] } || pkgs.find { |x| x['name'] == m[2] }
    return [e, m[1]]
  end
  [nil, nil]
end

info = Hash.new { |h, k| h[k] = { groups: Hash.new { |g, c| g[c] = { sites: 0, mods: Set.new } }, copies: Set.new } }
ARGV.flat_map { |f| File.readlines(f) }.map(&:chomp).reject(&:empty?).uniq.each do |l|
  path, count = l.split(": ")
  next unless path.start_with?('external-packages/')
  rel = path.sub('external-packages/', '')
  e, copy = entry_for(pkgs, rel)
  abort "no entry for #{rel}" unless e
  next if e['source'] && e['source']['tree']
  i = info[e['name']]
  i[:groups][copy][:sites] += count.to_i
  i[:groups][copy][:mods] << rel
  i[:copies] << copy if copy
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
  # the counts of the main copy, else of the first vendored copy
  g = i[:groups].key?(nil) ? i[:groups][nil] : i[:groups][i[:copies].to_a.sort.first]
  parts = ["a tab character in code is an error in this compiler, so #{plural(g[:sites], 'tab')} in #{plural(g[:mods].size, 'module')} #{g[:sites] == 1 ? 'is' : 'are'} spaces up to the next tab stop, as the lexer read #{g[:sites] == 1 ? 'it' : 'them'}; tabs in comments and strings stay"]
  copies = i[:copies].to_a.sort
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
puts "#{info.size} entries #{dry ? 'would be ' : ''}updated"
