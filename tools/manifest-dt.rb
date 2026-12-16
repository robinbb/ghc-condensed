# frozen_string_literal: true
# The manifest's `patched` field for the deriving-typeable removal
# (2026-12-14): per corpus package whose modules lost a Typeable deriving, a
# sentence with the module count.
#   manifest-dt.rb CHANGED.txt [--dry]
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
    # a vendored dependency without an entry of its own: the project's
    # root, when the project has one root
    unless e
      roots = pkgs.select { |x| x['project'] == m[1] && x['role'] == 'root' }
      # open-browser is cabal-install's dependency
      roots = roots.select { |x| x['name'] == 'cabal-install' } if m[1] == 'cabal'
      return [nil, m[1]] unless roots.size == 1 # a vendored dependency without an entry: git records its edit
      e = roots.first
    end
    return [e, m[1]]
  end
  [nil, nil]
end
SKIPPED = []
info = Hash.new { |h, k| h[k] = { groups: Hash.new { |g, c| g[c] = Set.new }, copies: Set.new } }
File.readlines(ARGV[0]).map(&:chomp).reject(&:empty?).each do |path|
  rel = path.sub('external-packages/', '')
  e, copy = entry_for(pkgs, rel)
  (SKIPPED << rel; next) unless e
  next if e['source'] && e['source']['tree']
  info[e['name']][:groups][copy] << rel
  info[e['name']][:copies] << copy if copy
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
  unless i[:groups].empty?
    g = i[:groups].key?(nil) ? i[:groups][nil] : i[:groups][i[:copies].to_a.sort.first]
    parts << "a derived Typeable instance is an error in this compiler, so #{plural(g.size, 'module')} #{g.size == 1 ? 'loses the Typeable of its' : 'lose the Typeable of their'} deriving clauses and standalone declarations (and the import it alone used)"
    copies = i[:copies].to_a.sort
    parts << "the #{copies.join(', ')} #{copies.size == 1 ? 'copy carries' : 'copies carry'} the same edit" unless copies.empty?
  end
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
  puts "#{name}: #{sentence[0, 110]}..."
end
File.write(MANIFEST, lines.join) unless dry
puts "#{info.size} entries #{dry ? 'would be ' : ''}updated; #{SKIPPED.size} vendored files without an entry skipped"
