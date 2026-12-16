#!/usr/bin/env ruby
# frozen_string_literal: true
# The DELETED-WARNINGS.md entry for -Wincomplete-record-updates, after
# -Wincomplete-record-selectors (alphabetical), and the count. Exact;
# aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
s = File.read('DELETED-WARNINGS.md')
abort 'count' unless s.scan("**15 warning flags deleted.**").size == 1
s = s.sub("**15 warning flags deleted.**", "**16 warning flags deleted.**")
anchor = "- Notes: An unsaturated selector is always reported. The fix is a match or\n  the selector written out as a total function with an error alternative; a\n  test of the selector's bottom cannot be written here.\n"
abort "anchor: #{s.scan(anchor).size}" unless s.scan(anchor).size == 1
entry = <<-'TXT'

`-Wincomplete-record-updates`

- Deleted: 2026-12-09.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns` in the record-update context
  (the code of every non-exhaustive match), an error with the warning's
  message: an update of a field that not every constructor of its type has,
  where the checker cannot prove the record is one of the constructors with
  the field; an update after a match that rules the others out, or through
  a pattern synonym a `COMPLETE` pragma covers, stays accepted.
- Groups: `-Wall`.
- Files: compiler 21, libraries 9, testsuite 21, docs 3, utils 9, hadrian 1,
  CLAUDE.md; corpus 70.
- Lines: +349 −282, net +67 (the matches before the updates, the Var
  setters' panic equations, the users guide's accepted shapes).
- Notes: The fix is a match before the update (an as-pattern, a case on the
  other constructors, a `COMPLETE` pragma) or a constructor application; a
  runtime `PatternMatchFail` now needs a `COMPLETE` pragma that lies.
TXT
s = s.sub(anchor) { anchor + entry }
File.write('DELETED-WARNINGS.md', s)
puts 'entry added'
