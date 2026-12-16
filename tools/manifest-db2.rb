#!/usr/bin/env ruby
# frozen_string_literal: true
# The manifest's `patched` field for the do-bind removal, regenerated
# after revisit-db.rb: for every corpus package whose files the rewrite,
# the revisit or the strip touched, a "Later hunk" sentence with the
# counts per form, appended to the entry's folded `patched` text (or a
# new field at the entry's end), greedy-wrapped at 76 with the field's
# four-space indent. Run on a manifest restored from HEAD. The sites come
# from the forms files revisit-db.rb writes (`path line col form`, later
# files overriding earlier ones for the same site); shake's reverted test
# drivers are described from the signature fix (sig-db.rb); the stripped
# files come from git against the site files.
#   manifest-db2.rb FORMS.tsv... [--dry]
require 'yaml'
require 'set'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dry = ARGV.delete('--dry')
MANIFEST = 'external-packages/manifest.yaml'
pkgs = YAML.load_file(MANIFEST)['packages'].select { |e| e['path'] }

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
  [nil, nil]
end

# the sites by their final form
forms = {}
ARGV.each do |f|
  File.readlines(f).each do |l|
    path, ln, col, form = l.chomp.split("\t")
    forms[[path, ln.to_i, col.to_i]] = form
  end
end

info = Hash.new { |h, k| h[k] = { forms: Hash.new(0), mods: Set.new, copies: Set.new, cabal: Set.new, pragmas: Set.new, strip_copies: Set.new, orphans: Set.new } }
forms.each do |(path, _, _), form|
  next unless path.start_with?('external-packages/')
  rel = path.sub('external-packages/', '')
  e, copy = entry_for(pkgs, rel)
  abort "no entry for #{rel}" unless e
  next if e['source'] && e['source']['tree']
  i = info[e['name']]
  i[:forms][form] += 1
  i[:mods] << rel
  i[:copies] << copy if copy
end
# shake's test drivers: 24 files, their `build` statements body statements
# again under the signature
SHAKE_DRIVERS = Dir.glob('external-packages/shake/src/Test/*.hs').count { |f| File.read(f).include?("test :: ([String] -> IO ()) -> IO ()\n") }
info['shake'][:mods] # ensure the entry exists even if no other site
site_files = info.values.flat_map { |i| i[:mods].to_a }.to_set
`git diff --name-only HEAD -- external-packages`.split("\n").each do |p|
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
  elsif rel =~ /shake\/src\/Test\// || rel =~ /\.(hs|lhs|hsc)\z/ && `git diff HEAD -- #{p}` =~ /^-.*-Wno-unused-do-bind|^-.*-fno-warn-unused-do-bind/
    i[:pragmas] << rel if `git diff HEAD -- #{p}` =~ /^-.*(-Wno-unused-do-bind|-fno-warn-unused-do-bind)/
  else
    # an import-only edit of a file with no site (the >>/>>= repairs)
    i[:pragmas] # nothing to say
  end
  i[:strip_copies] << copy if copy && !i[:cabal].empty?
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

FORM_WORDS = { 'void' => 'under void', 'keep' => 'bound to a wildcard (_ <- e)' }.freeze
def forms_phrase(forms)
  parts = []
  parts << "#{forms['void']} under void" if forms['void'].to_i.positive?
  parts << "#{forms['keep']} bound to a wildcard (_ <- e)" if forms['keep'].to_i.positive?
  rest = forms.reject { |k, _| %w[void keep].include?(k) }.sort_by { |_, n| -n }
  parts << "#{rest.sum { |_, n| n }} with the underscore form of their combinator (#{rest.map { |k, n| "#{k} #{n}" }.join(', ')})" unless rest.empty?
  parts.join(', ')
end

lines = File.readlines(MANIFEST)
info.sort.each do |name, i|
  parts = []
  total = i[:forms].values.sum
  if total.positive?
    parts << "a do statement that discards a value is an error in this compiler, so #{plural(total, 'such statement')} in #{plural(i[:mods].size, 'module')} discard#{total == 1 ? 's' : ''} the result explicitly, #{forms_phrase(i[:forms])}, the imports adjusted"
  end
  if name == 'shake'
    parts << "the #{SHAKE_DRIVERS} test drivers `test build` take the signature ([String] -> IO ()) -> IO () that testBuild requires, so their build statements, whose result type was only a type variable, need no annotation"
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
    lines.insert(k, "  patched: >-\n", *wrap(sentence).map { |l| l + "\n" })
  end
  puts "#{name}: #{sentence}"
end
File.write(MANIFEST, lines.join) unless dry
puts "#{info.size} entries #{dry ? 'would be ' : ''}updated"
