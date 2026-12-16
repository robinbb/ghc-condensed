#!/usr/bin/env ruby
# frozen_string_literal: true
# CLAUDE.md after the incomplete-record-updates deletion: the
# incomplete-patterns paragraph no longer names a flag a record update
# keeps, and a paragraph on the record-update error, its fix shapes and
# its measurement follows the record-selector one. Paragraphs are joined,
# edited and refilled at 76. Exact; aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
def fill(text)
  out = []
  cur = +''
  text.split(/\s+/).each do |w|
    if cur.empty? then cur = w.dup
    elsif cur.size + 1 + w.size <= 76 then cur << ' ' << w
    else out << cur; cur = w.dup
    end
  end
  out << cur
  out.join("\n") + "\n"
end
lines = File.read('CLAUDE.md').lines
# (a) the incomplete-patterns paragraph
s = lines.index { |l| l.start_with?('A pattern match that can fail is an error with no flag as well') } or abort 'no ip paragraph'
e = (s...lines.size).find { |i| lines[i] == "\n" } or abort 'no end'
b = lines[s...e].join.gsub("\n", ' ').strip
old = "(the former `-Wincomplete-uni-patterns`, deleted 2026-12-07); only a record update keeps a flag, `-Wincomplete-record-updates`, so a runtime `PatternMatchFail` can only come from a record update and a test of one goes through that."
abort "ip paragraph: #{b.scan(old).size} matches" unless b.scan(old).size == 1
b = b.sub(old) { "(the former `-Wincomplete-uni-patterns`, deleted 2026-12-07), and so must a record update (the former `-Wincomplete-record-updates`, deleted 2026-12-09), so no match fails by its shape and a runtime `PatternMatchFail` needs a `COMPLETE` pragma that lies (exceptionsrun001's `IsR1`)." }
lines[s...e] = [fill(b)]
# (b) the new paragraph after the record-selector one
s = lines.index { |l| l.start_with?('A record selector applied where it may fail is an error with no flag as') } or abort 'no irs paragraph'
e = (s...lines.size).find { |i| lines[i] == "\n" } or abort 'no end'
para = <<-'TXT'
A record update that may fail is an error with no flag as well (GHC-62161
in the record-update context, the code of every non-exhaustive match): an
update `r { f = e }` of a field that not every constructor of its type has,
where the checker cannot prove `r` is one of the constructors with the
field, stops the module, under `-w` too. The typechecker expands the update
into a case over those constructors (Note [Record Updates] in
GHC.Tc.Gen.Expr) and the checker treats that case like any other, with
long-distance information, so the fix is a match before the update: an
as-pattern (`f r@C1{} = r { f = e }`), a case whose other alternatives take
the constructors without the field (`case r of C2{} -> error ".."; _ -> r {
f = e }`), a `COMPLETE` pragma for a pattern synonym that covers the type
(the testsuite's `MyTuple`, `Bi` and T21898's `P`), or a constructor
application in place of an update of a default or of a function's result
(cmdargs's `Flag_` defaults, `mkTransStmt` in GHC.Hs.Utils, the `FunBind`
in GHC.Tc.Module's `it` binding); the compiler's Var setters match `Id {}`
or `TcTyVar {}` and panic otherwise, what the update did. The flag was in
`-Wall`, so the tree's sites hid behind `-Wno-incomplete-record-updates`
pragmas, found by grep (20 modules: 14 of the compiler with 23 sites in 11
of them, the other three stale; haddock's four, check-exact's and
ghc-internal's IntTable stale) and typechecked one-shot with the pragma
dropped and the flag forced (`tools/scan-iru.rb`, the stage0 compiler
and Hadrian's flags; `oneshot-iru.rb` chains modules whose interfaces
changed through a private copy of the build's, which the home-unit cheap
check cannot do for a DsMessage of the copy against the package's);
`build-warnings/sweep.rb --flag incomplete-record-updates --code 62161` for
the test roots (20 sites in 11 files, filtered on "In a record update",
the code being shared); `tools/scan-corpus-iru.rb`, which runs
`external-packages/typecheck.rb` over every component of the corpus with
the flag forced (15 sites in 4 packages; about 50 components the tool
cannot typecheck hide theirs, so the tier runs are the record). The
recompilation test RecompCompletePragma shows recompilation through the
error itself and a missing-signature canary, since no COMPLETE-dependent
warning is left.
TXT
lines.insert(e + 1, fill(para.gsub("\n", ' ')), "\n")
File.write('CLAUDE.md', lines.join)
puts 'CLAUDE.md edited'
