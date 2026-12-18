# frozen_string_literal: true
# The manifest's `patched` field for the noncanonical-monad-instances
# removal (2026-12-18): per corpus package whose Applicative and Monad
# instances were made canonical, or whose files lost the flag in any
# spelling, a sentence with the counts. CHANGED.txt lists the corpus files
# the round edited.
#   manifest-ncmd.rb CHANGED.txt [--dry]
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
# a file whose diff touches only lines naming the flag lost the flag alone
def flag_only?(path)
  d = `git diff -U0 -- '#{path}'`.lines.grep(/\A[-+](?![-+])/)
  !d.empty? && d.all? { |l| l.include?('noncanonical-monad-instances') || l.strip.size <= 1 || l =~ /\A[-+]\s*\{-# OPTIONS(_GHC)? #-\}\s*\z/ }
end
SKIPPED = []
info = Hash.new { |h, k| h[k] = { renamed: Hash.new { |g, c| g[c] = Set.new }, flags: Hash.new { |g, c| g[c] = Set.new }, copies: Set.new } }
File.readlines(ARGV[0]).map(&:chomp).reject(&:empty?).each do |path|
  rel = path.sub('external-packages/', '')
  e, copy = entry_for(pkgs, rel)
  (SKIPPED << rel; next) unless e
  next if e['source'] && e['source']['tree']
  info[e['name']][flag_only?(path) ? :flags : :renamed][copy] << rel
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
  g = pick.(i[:renamed])
  f = pick.(i[:flags])
  parts = []
  lead = "a Monad instance's return other than pure or (>>) other than (*>), and an Applicative pure or (*>) defined through them, are errors in this compiler"
  parts << "#{lead}, so #{plural(g.size, 'module')} #{g.size == 1 ? 'makes its instances' : 'make their instances'} canonical: a return or (>>) deleted, its body moved into pure or (*>) where that was defined through it, or Applicative derived beside a derived Monad" unless g.empty?
  parts << "#{g.empty? ? "#{lead} and " : ''}-Wnoncanonical-monad-instances is gone with the flag, so #{plural(f.size, 'file')} #{f.size == 1 ? 'drops it' : 'drop it'}" unless f.empty?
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
