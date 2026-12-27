# frozen_string_literal: true
# The manifest's `patched` field for the LexicalNegation removal
# (2026-12-26): per corpus package with a minus sign respelt, an import of
# negate that only a negative literal used dropped, or a pragma stripped, a
# sentence with the counts. CHANGED.txt lists the corpus files edited.
#   manifest-ln.rb CHANGED.txt [--dry]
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
# what the diff of a file did: respelt a minus, trimmed an import, or lost a pragma
def kinds(path)
  del = `git diff -U0 HEAD -- '#{path}'`.lines.grep(/\A-(?!--)/).map { |l| l[1..] }
  prag = del.select { |l| l =~ /LexicalNegation|NegativeLiterals/ }
  rest = (del - prag).reject { |l| l.strip.empty? || l =~ /\A\s*#-\}|\A\{-# LANGUAGE\s*\z/ }
  imp = rest.select { |l| l =~ /\bnegate\b/ && l =~ /\A>?\s*(import\b|[(,\w])/ && l !~ /[=]|<-|->/ }
  k = []
  k << :minus unless (rest - imp).empty?
  k << :import unless imp.empty?
  k << :flags unless prag.empty?
  k
end
SKIPPED = []
info = Hash.new { |h, k| h[k] = { minus: Hash.new { |g, c| g[c] = Set.new }, import: Hash.new { |g, c| g[c] = Set.new }, flags: Hash.new { |g, c| g[c] = Set.new }, copies: Set.new } }
File.readlines(ARGV[0]).map(&:chomp).reject(&:empty?).each do |path|
  rel = path.sub('external-packages/', '')
  e, copy = entry_for(pkgs, rel)
  (SKIPPED << rel; next) unless e
  next if e['source'] && e['source']['tree']
  kinds(path).each { |k| info[e['name']][k][copy] << rel }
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
  pick = ->(h) { h.key?(nil) ? h[nil] : (h.empty? ? Set.new : h[h.keys.sort_by(&:to_s).first]) }
  m, g, f = %i[minus import flags].map { |k| pick.(i[k]).size }
  parts = []
  lead = 'a minus sign before an operand and after a space is a negation in this compiler, and a negative literal calls no negate'
  parts << "#{plural(m, 'module')} #{m == 1 ? 'spells its' : 'spell their'} negations and subtractions so" if m.positive?
  parts << "#{plural(g, 'module')} #{g == 1 ? 'drops an' : 'drop'} unused import#{g == 1 ? '' : 's'} of negate" if g.positive?
  parts << "#{plural(f, 'file')} #{f == 1 ? 'loses its' : 'lose their'} LexicalNegation or NegativeLiterals pragma" if f.positive?
  parts[0] = "#{lead}, so #{parts[0]}" unless parts.empty?
  copies = i[:copies].to_a.sort
  parts << "the #{copies.join(', ')} #{copies.size == 1 ? 'copy carries' : 'copies carry'} the same edit" unless copies.empty?
  next if parts.empty?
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
  puts "#{name}: #{sentence[0, 120]}"
end
File.write(MANIFEST, lines.join) unless dry
puts "#{info.size} entries #{dry ? 'would be ' : ''}updated; #{SKIPPED.size} vendored files without an entry skipped"
