#!/usr/bin/env ruby
# frozen_string_literal: true
# Append a "Later hunk" note to the patched field of every manifest entry
# whose cabal file trim-deps.rb edited (adding the field after `tests:`
# when absent), from the JSON log of its actions: the build-depends each
# component lost, and the dependency a component kept under
# -Wwarn=unused-packages with the reason. A vendored copy under
# projects/*/vendored/ is noted on the entry of the package it copies
# when there is one, else on the project's root entry. Run from the
# repository root.   manifest-notes-upk.rb ACTIONS.json [--dry]
require 'yaml'
require 'json'
acts = JSON.parse(File.read(ARGV[0]))
dry = ARGV.include?('--dry')
m = YAML.safe_load(File.read('external-packages/manifest.yaml'), aliases: true)
pk = m.is_a?(Hash) ? (m['packages'] || m.values.flatten) : m
paths = pk.map { |p| [p['path'], p['name']] }.reject { |p, _| p.nil? }.sort_by { |p, _| -p.size }
names = pk.map { |p| p['name'] }
PROJECT_ROOT = { 'cabal' => 'cabal-install', 'purescript' => 'purescript', 'libtests' => 'hpc-bin' }.freeze
PROJECT_WORD = { 'cabal' => 'cabal', 'purescript' => 'PureScript', 'libtests' => 'libtests' }.freeze
E = 'an unused package is an error in this compiler, so '

# entry name -> { comp label -> { trimmed: [deps], kept: [[dep, why]] } }, plus copies
by = Hash.new { |h, k| h[k] = Hash.new { |hh, kk| hh[kk] = { trimmed: [], kept: [], resolved: [], moved: [], imported: [], dropped: [] } } }
copies = Hash.new { |h, k| h[k] = [] }
acts.each do |a|
  rel = a['path'].sub('external-packages/', '')
  label = if a['name'].nil? then (a['kind'] || 'library') else "#{a['kind'] || 'component'} '#{a['name']}'" end
  hit = paths.find { |p, _| rel.start_with?(p + '/') }
  key = if hit
          hit[1]
        elsif rel =~ %r{\Aprojects/([^/]+)/vendored/([^/]+)/}
          proj, ver = Regexp.last_match.captures
          base = ver.sub(/-\d[\d.]*\z/, '')
          if names.include?(base)
            copies[base] << PROJECT_WORD[proj]
            next
          end
          label = "the private #{ver} copy's #{label}"
          PROJECT_ROOT[proj]
        elsif rel.start_with?('projects/')
          next # the libtests wrappers are edited at their in-tree source
        else
          warn "unplaced: #{rel}"
          next
        end
  case a['action']
  when /\Atrimmed \d+ after resolving its version macros for (\S+) in (.*?)(?: \(\d+ sites\))?\z/
    by[key][label][:resolved] << [a['dep'], Regexp.last_match(1), Regexp.last_match(2)]
  when /\Atrimmed/ then by[key][label][:trimmed] << a['dep']
  when /\Amoved out of common stanza (\S+) \((.*)\)/
    by[key][label][:moved] << [a['dep'], Regexp.last_match(1), Regexp.last_match(2)]
  when /\Aimported (\S+) \(\) in (\S+)/
    by[key][label][:imported] << [a['dep'], Regexp.last_match(1), Regexp.last_match(2)]
  when /\Akept \((.*)\)/ then by[key][label][:kept] << [a['dep'], Regexp.last_match(1)]
  when /\Adropped (.*)/ then by[key][label][:dropped] << Regexp.last_match(1)
  end
end

notes = {}
by.each do |key, comps|
  parts = []
  comps.each do |label, info|
    unless info[:trimmed].empty?
      parts << "the #{label} loses #{info[:trimmed].uniq.sort.join(', ')}, which no module of it imports"
    end
    info[:resolved].each do |dep, ver, files|
      parts << "the #{label} loses #{dep}, whose version macros alone its sources used (resolved for #{dep}-#{ver} in #{files})"
    end
    info[:moved].each do |dep, common, where|
      parts << "#{dep} leaves the common stanza #{common} (#{where.start_with?('into') ? "moves #{where}, which import it" : where})"
    end
    info[:imported].each do |dep, mod, file|
      parts << "#{file} imports #{mod} () so that #{dep}, whose modules the #{label} only re-exports, counts as used"
    end
    info[:dropped].each do |what|
      parts << "the #{label} loses #{what}, so the check runs there"
    end
    info[:kept].each do |dep, why|
      parts << "the #{label} keeps #{dep} under -Wwarn=unused-packages (#{why.start_with?('reexported') ? 'it only re-exports its modules' : 'only its CPP macros are used'})"
    end
  end
  note = E + parts.join('; ')
  cs = copies[key].uniq
  note += "; the #{cs.join(', ')} #{cs.size == 1 ? 'copy carries' : 'copies carry'} the same edit" unless cs.empty?
  notes[key] = note
end

text = File.read('external-packages/manifest.yaml')
lines = text.lines
out = []
i = 0
done = []
while i < lines.size
  l = lines[i]
  out << l
  if (mm = l.match(/\A- name: (\S+)\s*\z/)) && notes[mm[1]]
    name = mm[1]
    # find the entry's end
    j = i + 1
    j += 1 while j < lines.size && !lines[j].start_with?('- name: ')
    entry = lines[i + 1...j]
    pi = entry.index { |x| x.start_with?('  patched:') }
    if pi
      k = pi + 1
      k += 1 while k < entry.size && entry[k].start_with?('    ')
      last = entry[k - 1]
      entry[k - 1] = last.rstrip + "." + "\n" unless last.rstrip.end_with?('.')
      # a second note of this run joins the first
      prev = entry[pi...k].index { |x| x.include?('Later hunk: an unused package is an error') }
      if prev
        entry[pi + prev] = entry[pi + prev].rstrip.sub(/\.?\z/, '') + "; #{notes[name].sub(/\Aan unused package is an error in this compiler, so /, '')}\n"
      else
        entry.insert(k, "    Later hunk: #{notes[name]}\n")
      end
    else
      ti = entry.index { |x| x.start_with?('  tests:') } || entry.size - 1
      entry.insert(ti + 1, "  patched: >-\n", "    deliberate exception to the no-modification rule: #{notes[name]}\n")
    end
    out.concat(entry)
    done << name
    i = j
  else
    i += 1
  end
end
missing = notes.keys - done
warn "entries not found: #{missing.join(' ')}" unless missing.empty?
if dry
  notes.each { |k, v| puts "#{k}: #{v}" }
else
  File.write('external-packages/manifest.yaml', out.join)
  puts "noted #{done.size} entries"
end
