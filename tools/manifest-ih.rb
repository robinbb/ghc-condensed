#!/usr/bin/env ruby
# frozen_string_literal: true
# The manifest's `patched` field for the -Winvalid-haddock removal
# (2026-12-17): for every corpus package whose cabal file the strip
# relieved of the flag, a "Later hunk" sentence appended to the entry's
# folded `patched` text (or a new field at the entry's end), greedy-wrapped
# at 76 with the field's four-space indent. The input lists the changed
# files, one repo-relative path per line.
#   manifest-ih.rb CHANGED.txt [--dry]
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

names = []
ARGV.flat_map { |f| File.readlines(f) }.map(&:chomp).reject(&:empty?).uniq.each do |path|
  rel = path.sub('external-packages/', '')
  e, copy = entry_for(pkgs, rel)
  abort "no entry for #{rel}" unless e && copy.nil?
  next if e['source'] && e['source']['tree']
  names << e['name']
end
count = names.tally
names = names.uniq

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
names.sort.each do |name|
  sentence = "Later hunk: the cabal file#{count[name] > 1 ? 's lose' : ' loses'} -Winvalid-haddock, a flag this compiler lacks."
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
puts "#{names.size} entries #{dry ? 'would be ' : ''}updated"
