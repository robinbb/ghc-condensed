#!/usr/bin/env ruby
# frozen_string_literal: true
# The DELETED-WARNINGS.md entry for -fmax-pmcheck-models under "Changed
# defaults" (a flag kept, its default raised, its diagnostic an error), with
# the file and line counts from git, and the commit message draft at
# _build-work/commit-pmc.txt. Aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
new_files = %w[testsuite/tests/pmcheck/should_compile/pmcOrPatsLimit.hs testsuite/tests/pmcheck/should_compile/pmcOrPatsLimit.stderr]
add = del = 0
`git diff --numstat`.lines.each do |l|
  a, d, p = l.split("\t")
  next if p.strip.start_with?('external-packages/') || p.strip == 'DELETED-WARNINGS.md'
  add += a.to_i
  del += d.to_i
end
add += new_files.sum { |f| File.readlines(f).size }
corpus = `git diff --name-only -- external-packages`.lines.size
counts = Hash.new(0)
(`git diff --name-only`.lines.map(&:strip) + new_files).each do |p|
  next if p == 'DELETED-WARNINGS.md'
  counts[case p
         when %r{\Acompiler/} then 'compiler'
         when %r{\Atestsuite/} then 'testsuite'
         when %r{\Anofib/} then 'nofib'
         when %r{\Adocs/} then 'docs'
         when %r{\Aexternal-packages/} then 'corpus'
         else p
         end] += 1
end
puts "files: #{counts.inspect}; lines +#{add} -#{del}; corpus #{corpus}"
entry = <<-EOS
`-fmax-pmcheck-models`

- Changed: 2026-12-09.
- Now: 10,000 by default (GHC's 30), and a match that needs more models
  than the limit allows is an error with no flag: the pattern-match
  checker never continues with an unrefined model set, which could report
  a match as non-exhaustive that is not or miss a redundant clause, each
  an error here.
- Codes: GHC-61505, `DsMaxPmCheckModelsReached`, an error naming the flag
  (it was a warning with no flag, printed only when the approximate check
  found something to report).
- Groups: none (an `-f` flag).
- Files: compiler #{counts['compiler']}, testsuite #{counts['testsuite']}, nofib #{counts['nofib']}, docs #{counts['docs']}, CLAUDE.md;
  corpus #{corpus} (`typecheck.rb`, `manifest.yaml`, five package files).
- Lines: +#{add} −#{del}, net +#{add - del} (ConstantFold's folding tables in chunks
  of five rules; pmcOrPatsLimit is a new test).
- Notes: Three shapes defeat any limit: a guard chain or view-pattern
  table, a string literal pattern (expanded per character), a where-bound
  match inheriting its equation's uncovered set. Six modules carry a
  pragma with their measured limit.

EOS
path = 'DELETED-WARNINGS.md'
src = File.read(path)
anchor = "**Changed** for the date and **Now** for the new default.\n\n"
abort 'no Changed defaults anchor' unless src.scan(anchor).size == 1
File.write(path, src.sub(anchor) { anchor + entry })
puts 'edited DELETED-WARNINGS.md'
long = File.readlines(path).each_with_index.select { |l, _| l.chomp.size > 76 }.map { |_, i| i + 1 }
puts "lines over 76: #{long.inspect}" unless long.empty?
