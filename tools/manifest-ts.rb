# frozen_string_literal: true
# The manifest's `patched` field for the trustworthy-safe removal
# (2026-12-31): per corpus package with a module newly marked Safe, or with
# files that lost the flag, a sentence with the counts. Reads the changes
# from `git diff HEAD`, so it runs once, before the commit.
#   manifest-ts.rb [--dry]
require 'yaml'
ROOT = File.expand_path('..', __dir__)
Dir.chdir(ROOT)
dry = ARGV.delete('--dry')
MANIFEST = 'external-packages/manifest.yaml'
pkgs = YAML.load_file(MANIFEST)['packages'].select { |e| e['path'] }

# The manifest entry of a corpus file, and the project whose copy it is in.
def entry_for(pkgs, rel)
  own = pkgs.select { |x| rel.start_with?("#{x['path']}/") }.max_by { |x| x['path'].size }
  return [own, nil] if own
  m = rel.match(%r{\Aprojects/([^/]+)/vendored/([^/]+)-[0-9][^/]*/}) or return [nil, nil]
  [pkgs.find { |x| x['name'] == m[2] && !x['project'] } || pkgs.find { |x| x['name'] == m[2] }, m[1]]
end

def plural(n, word) = "#{n} #{word}#{n == 1 ? '' : 's'}"

def wrap(text, indent = 4, width = 76)
  text.split.each_with_object([+'']) do |w, out|
    if out.last.empty? then out.last << w
    elsif indent + out.last.size + 1 + w.size <= width then out.last << ' ' << w
    else out << w.dup
    end
  end.map { |l| (' ' * indent) + l }
end

info = Hash.new { |h, k| h[k] = { marks: Hash.new(0), flags: Hash.new(0) } }
skipped = []
`git diff HEAD --name-only -- external-packages`.split("\n").each do |path|
  next unless path.match?(/\.(hs|hsc|lhs|cabal)\z/)
  rel = path.delete_prefix('external-packages/')
  entry, copy = entry_for(pkgs, rel)
  (skipped << rel; next) unless entry
  diff = `git diff HEAD -U0 -- '#{path}'`
  info[entry['name']][:marks][copy] += 1 if diff.match?(/^\+.*LANGUAGE.*\bSafe\b/)
  info[entry['name']][:flags][copy] += 1 if diff.match?(/^-.*trustworthy-safe/)
end

lines = File.readlines(MANIFEST)
info.sort.each do |name, i|
  own = ->(h) { h.key?(nil) ? h[nil] : h.values.max || 0 }
  marks, flags = own.(i[:marks]), own.(i[:flags])
  parts = []
  if marks.positive?
    parts << 'a module marked Trustworthy that this compiler infers Safe is an error, so ' \
             "#{plural(marks, 'module')} #{marks == 1 ? 'is' : 'are'} marked Safe"
  end
  if flags.positive?
    parts << "-Wtrustworthy-safe is #{marks.positive? ? 'gone' : 'an error with no flag in this compiler'}, " \
             "so #{plural(flags, 'file')} #{flags == 1 ? 'drops' : 'drop'} the flag"
  end
  copies = (i[:marks].keys + i[:flags].keys).compact.uniq.sort
  unless copies.empty?
    parts << "the #{copies.join(', ')} #{copies.size == 1 ? 'copy carries' : 'copies carry'} the same edit"
  end
  sentence = "#{parts.join('; ')}."
  start = lines.index("- name: #{name}\n") or abort "entry #{name} not found"
  stop = ((start + 1)...lines.size).find { |k| lines[k].start_with?('- name: ') } || lines.size
  if (pat = (start...stop).find { |k| lines[k].match?(/\A  patched: >-\s*\z/) })
    k = pat + 1
    k += 1 while k < stop && lines[k].start_with?('    ')
    lines.insert(k, *wrap("Later hunk: #{sentence}").map { |l| "#{l}\n" })
  else
    k = stop
    k -= 1 while k > start && lines[k - 1].strip.empty?
    lines.insert(k, "  patched: >-\n", *wrap(sentence[0].upcase + sentence[1..]).map { |l| "#{l}\n" })
  end
  puts "#{name}: #{sentence}"
end
File.write(MANIFEST, lines.join) unless dry
puts "#{info.size} entries #{dry ? 'would be ' : ''}updated; without an entry of their own:", skipped
