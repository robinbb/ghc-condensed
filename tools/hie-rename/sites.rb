#!/usr/bin/env ruby
# frozen_string_literal: true
#
# The -Wname-shadowing sites (GHC-63397) of compiler output, for rename.rb:
# one line per site, path<TAB>line<TAB>col<TAB>name, the path made absolute
# against BASE, deduplicated. With --provenance a fifth column says what
# the binding hides: local, toplevel or import.
#
#   sites.rb BASE LOG... [--provenance]
prov = ARGV.delete('--provenance')
base, *logs = ARGV
abort 'sites.rb BASE LOG... [--provenance]' unless base && !logs.empty?
seen = {}
srcs = {}
logs.each do |log|
  ls = File.binread(log).force_encoding('UTF-8').scrub.lines
  ls.each_with_index do |l, i|
    next unless l =~ /\A(?:\S*?\| )?(\S+?):(\d+):(\d+)(?:-\d+)?: (?:warning|error): \[GHC-63397\]/
    path, line, col = Regexp.last_match(1), Regexp.last_match(2), Regexp.last_match(3)
    rest = ls[i + 1, 5].take_while { |x| x !~ /\A\s*(\d+ )?\|/ && x.strip != "" }.join
    # parallel builds interleave diagnostics: take the name the source has
    # at the site, among those the next lines report
    abs = File.expand_path(path, base)
    src = (srcs[abs] ||= File.file?(abs) ? File.binread(abs).force_encoding('UTF-8').scrub.lines : [])
    cands = ls[i + 1, 6].join.scan(/binding for ‘(.*?)’/).flatten
    # a generated lexer's LINE pragmas can be a few lines off (alex):
    # accept the name a nearby line has at the column
    name = [0, *(1..6).flat_map { |d| [d, -d] }].lazy.map do |d|
      cands.find { |n| line.to_i + d >= 1 && src[line.to_i + d - 1].to_s[col.to_i - 1, n.size] == n }
    end.find(&:itself)
    unless name
      warn "unmatched\t#{abs}\t#{line}\t#{col}\t#{cands.join(',')}"
      next
    end
    kind = rest =~ /bound at/ ? 'local' : rest =~ /imported from/ ? 'import' : rest =~ /defined at/ ? 'toplevel' : 'other'
    key = [abs, line, col, name]
    next if seen[key]
    seen[key] = kind
  end
end
seen.each { |k, v| puts((prov ? k + [v] : k).join("\t")) }
