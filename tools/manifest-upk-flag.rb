# frozen_string_literal: true
# The manifest's `patched` field for the removal of -Wunused-packages
# (2026-12-20): per corpus package whose cabal files lost the flag, which
# this compiler no longer has, a sentence with the count. CHANGED.txt lists
# the corpus files the strip edited.
#   manifest-upk-flag.rb CHANGED.txt [--dry]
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
    unless e
      roots = pkgs.select { |x| x['project'] == m[1] && x['role'] == 'root' }
      return [nil, m[1]] unless roots.size == 1
      e = roots.first
    end
    return [e, m[1]]
  end
  [nil, nil]
end
SKIPPED = []
info = Hash.new { |h, k| h[k] = { files: Hash.new { |g, c| g[c] = Set.new }, copies: Set.new } }
File.readlines(ARGV[0]).map(&:chomp).reject(&:empty?).each do |path|
  rel = path.sub('external-packages/', '')
  e, copy = entry_for(pkgs, rel)
  (SKIPPED << rel; next) unless e
  next if e['source'] && e['source']['tree']
  info[e['name']][:files][copy] << rel
  info[e['name']][:copies] << copy if copy
end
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
  h = i[:files]
  f = h.key?(nil) ? h[nil] : h[h.keys.sort_by(&:to_s).first]
  n = f.size
  what = n == 1 ? 'the cabal file loses' : "#{n} cabal files lose"
  parts = ["#{what} -Wunused-packages, a flag this compiler lacks (an unused package is an error with no flag)"]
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
    first = sentence.delete_prefix('Later hunk: ')
    first = first[0].upcase + first[1..]
    lines.insert(k, "  patched: >-\n", *wrap(first).map { |l| l + "\n" })
  end
  puts "#{name}: #{sentence[0, 110]}"
end
File.write(MANIFEST, lines.join) unless dry
puts "#{info.size} entries #{dry ? 'would be ' : ''}updated; #{SKIPPED.size} vendored files without an entry skipped: #{SKIPPED.join(' ')}"
