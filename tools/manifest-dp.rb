# frozen_string_literal: true
# The manifest's `patched` field for the dead-pragma removal (2026-12-15):
# per corpus package edited for the five flags, a sentence from the table
# below, with the copies that carry the same edit.
#   manifest-dp.rb CHANGED.txt [--dry]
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
      roots = roots.select { |x| x['name'] == 'cabal-install' } if m[1] == 'cabal'
      return [nil, m[1]] unless roots.size == 1
      e = roots.first
    end
    return [e, m[1]]
  end
  [nil, nil]
end
RULE = 'a rule that may never fire is an error in this compiler, so '
BANG = 'a strictness flag on an unlifted field is an error in this compiler, so '
TABLE = {
  %r{adjunctions} => RULE + 'the "tabulate/index" rules of Data.Functor.Rep and Data.Functor.Contravariant.Rep, on the class method `index`, are deleted, and the cabal file\'s -Wno-inline-rule-shadowing with them',
  %r{conduit} => RULE + '`fuse`, `(.|)`, `runConduitPure` and `runConduitRes` take phased INLINE pragmas for the fusion rules that mention them, and the three rules on base\'s `maybe` and `either`, which cannot take one, are deleted with the helper `await\'`',
  %r{mono-traversable} => 'a rule whose left-hand side gives rise to equality constraints is an error in this compiler, so the five `ointercalate` rules of Data.MonoTraversable, which GHC dropped, are deleted',
  %r{basement} => BANG + 'Basement.UTF8.Table\'s `unTable` loses its bang',
  %r{unordered-containers} => BANG + 'the two array fields of Data.HashMap.Internal.Array lose their bangs',
  %r{byteable} => RULE + '`constEqBytes` takes a NOINLINE [1] pragma for its rule',
  %r{unix-time} => RULE + 'the rule on base\'s `fromIntegral`, which cannot take a phase, is deleted',
  %r{IfElse} => RULE + '`maybeMP` takes a phased INLINE pragma for its rule',
}.freeze
SKIPPED = []
info = Hash.new { |h, k| h[k] = { text: nil, copies: Set.new } }
File.readlines(ARGV[0]).map(&:chomp).reject(&:empty?).each do |path|
  rel = path.sub('external-packages/', '')
  e, copy = entry_for(pkgs, rel)
  (SKIPPED << rel; next) unless e
  next if e['source'] && e['source']['tree']
  text = TABLE.find { |re, _| rel =~ re }&.last or abort "no sentence for #{rel}"
  info[e['name']][:text] = text
  info[e['name']][:copies] << copy if copy
end
def wrap(text, indent = 4, width = 76)
  out = []
  line = +''
  text.split.each do |w|
    if line.empty? then line = w.dup
    elsif indent + line.size + 1 + w.size <= width then line << ' ' << w
    else out << line; line = w.dup
    end
  end
  out << line unless line.empty?
  out.map { |l| (' ' * indent) + l }
end
lines = File.readlines(MANIFEST)
info.sort.each do |name, i|
  parts = [i[:text]]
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
  puts "#{name}: #{sentence[0, 100]}..."
end
File.write(MANIFEST, lines.join) unless dry
puts "#{info.size} entries #{dry ? 'would be ' : ''}updated; #{SKIPPED.size} vendored files without an entry skipped: #{SKIPPED.join(' ')}"
