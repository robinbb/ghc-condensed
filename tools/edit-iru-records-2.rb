#!/usr/bin/env ruby
# frozen_string_literal: true
# After the build-and-test round of the incomplete-record-updates
# deletion: the build facts and the run's three findings go into the
# commit draft, CLAUDE.md's paragraph and the DELETED-WARNINGS.md entry's
# file count. Touched paragraphs are refilled greedily at 76.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'

def fill(text, width = 76)
  words = text.split(/\s+/)
  lines = []
  cur = +''
  words.each do |w|
    if cur.empty?
      cur = w.dup
    elsif cur.size + 1 + w.size <= width
      cur << ' ' << w
    else
      lines << cur
      cur = w.dup
    end
  end
  lines << cur unless cur.empty?
  lines.join("\n") + "\n"
end

def edit(path)
  f = File.join(ROOT, path)
  s = File.read(f)
  t = yield s.dup
  raise "#{path}: unchanged" if t == s
  File.write(f, t)
  puts "#{path}: edited"
end

# One paragraph (blank-line delimited) that contains `key`, replaced by
# the block's refilled text.
def repara(s, key)
  paras = s.split("\n\n", -1)
  i = paras.index { |p| p.include?(key) }
  raise "paragraph with #{key.inspect} not found" unless i
  paras[i] = yield(paras[i]).strip
  paras[i] = fill(paras[i]).chomp
  paras.join("\n\n")
end

edit('_build-work/commit-iru.txt') do |s|
  s = repara(s, 'Build: BUILD.') do |p|
    p.sub('Build: BUILD.', 'Build: incremental with `--keep-going`, 849 s, 0 warnings up (3 baseline sites in stage-0 modules the warm build did not recompile).')
  end
  s = repara(s, 'Testsuite: TESTSUITE.') do |p|
    p.sub('Testsuite: TESTSUITE.', 'The run found three sites the sweep could not see: overloadedrecfldsfail06b\'s two updates, behind a `-Werror=ambiguous-fields` warning, which does not stop the desugarer (each follows a match on its constructor now, and the warning\'s position moves), and the updates typed at the GHCi prompt in T11985 and T22125, a `.script` being outside the sweep: T22125\'s `f` matches `MkDInt` first, and T11985\'s update follows a positive match on its synonym (`case (1, 2) of { p@Point{} -> p { x = 3 }; .. }`), since a `COMPLETE` pragma typed at the prompt is not carried to later statements (the interactive context holds no complete matches). First run: 11,138 tests, those 3 unexpected failures and nothing else; TESTSUITE. A hand check of 21 cases: every spelling unrecognised and gone from `--show-options`; an update of a partial field, one under `-w`, two sites reported twice, one through a pattern synonym without a COMPLETE pragma, one of a function\'s result and a type-changing one, each an error with no flag tag; and the accepted shapes (an update after an as-pattern, after a case on the other constructor, through a synonym a COMPLETE pragma covers, of a total field, of a one-constructor record, a type-changing update after a match, a constructor application in place of an update).')
  end
  s
end

edit('CLAUDE.md') do |s|
  repara(s, 'A record update that may fail is an error with no flag as well') do |p|
    old = 'typecheck hide theirs, so the tier runs are the record).'
    raise 'claude anchor' unless p.include?(old)
    p.sub(old, 'typecheck hide theirs, so the tier runs are the record); the testsuite run found three more: two updates typed at the GHCi prompt (T11985, T22125; a `.script` is outside the sweep) and one behind a `-Werror=` warning, which does not stop the desugarer (overloadedrecfldsfail06b). A `COMPLETE` pragma typed at the prompt is not carried to later statements (the interactive context holds no complete matches), so an update through a synonym there follows a positive match on it (`case e of { p@Point{} -> p { x = 3 }; _ -> error ".." }`).')
  end
end

edit('DELETED-WARNINGS.md') do |s|
  old = "- Files: compiler 21, libraries 9, testsuite 21, docs 3, utils 9, hadrian 1,\n  CLAUDE.md; corpus 70."
  raise 'dw anchor' unless s.include?(old)
  s.sub(old, "- Files: compiler 21, libraries 9, testsuite 25, docs 3, utils 9, hadrian 1,\n  CLAUDE.md; corpus 70.")
end
