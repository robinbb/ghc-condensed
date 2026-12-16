#!/usr/bin/env ruby
# frozen_string_literal: true
# CLAUDE.md: the model-limit text leaves the redundant-match paragraph for
# a paragraph of its own after it, with the corpus lessons of round 3;
# both paragraphs greedy-wrapped at 76. Aborts on a miss.
p = '/home/anon/repos/robinbb/ghc-condensed/CLAUDE.md'
lines = File.read(p).lines
s = lines.index { |l| l.start_with?('A redundant pattern match is an error with no flag as well') } or abort 'no paragraph'
e = (s...lines.size).find { |i| lines[i] == "\n" } or abort 'no paragraph end'
para = lines[s...e].join
cut = para[/ The\nchecker never approximates either:.*?`TYPECHECK_GHC` set to it\. Never\nreach for/m] or abort 'no inserted text'
a = para.sub(cut, ' Never reach for')
b = <<-'EOS'
The checker never approximates either: a match that needs more models than
`-fmax-pmcheck-models` allows is an error with no flag, GHC-61505, naming
the flag, and desugaring stops at it (the desugarer takes a module's
top-level bindings last first, so the last such match is the one
reported), since GHC's continuing with the unrefined model set could
report a match as non-exhaustive that is not, an error here, or miss a
redundant clause, which the precise check then finds (nofib's anna had
one). The default is 10,000, not GHC's 30: at 30 the limit was reached in
41 compiler modules, 28 files of the test roots and 6 corpus packages,
mostly by a nested or where-bound match inheriting a large uncovered set,
at 10,000 in five compiler modules, one test and three corpus packages.
The default's value costs nothing for a match under it (the compiler's
modules allocate the same at 1,000 and 10,000); what costs is the precise
check of a match GHC throttled at 30, fixed by the match, not the limit:
haddock's pass over the compiler allocates 35 percent more, 19 GB of it
in X86 CodeGen, and the limit only caps what a pathological match spends
before its error (ConstantFold took 25 GB at a million). Three shapes
defeat any limit, and the fix for each: a guard chain or a table of view
patterns multiplies the uncovered set by the number of guards of every
alternative (ConstantFold's folding-rule tables are matched in chunks of
five rules tried in order, ShellCheck's `bashism` in three groups of
fifteen equations each falling through to the next, and `caseRules` has
one guard per equation); a string literal in a pattern is expanded per
character (ShellCheck's `asStr -> Just "test"` and texmath's delimiters:
compare the literal in a guard, or raise the limit); a where-bound
function inherits its equation's uncovered set as long-distance
information (texmath's `matchedPair`, StgToCmm's `is_cmp_op`: lift it to
the top level, or raise the limit). A module whose need is sane carries
an `OPTIONS_GHC -fmax-pmcheck-models` pragma with the measured limit:
four compiler modules up to 200,000 (X86 CodeGen's `condIntCode'`, 2.3
GB, 20 s), texmath's Typst writer 100,000, purescript's Entailment
50,000. The measurement is a one-shot typecheck of every compiler module
with the stage0 compiler of the failed build and Hadrian's flags
(`tools/scan-compiler-pmc.rb`, `bucket-pmc.rb` for the limit each
needs, `scan-alloc-pmc.rb` for the cost), `build-warnings/sweep.rb` with
that compiler, and `external-packages/typecheck.rb` over every corpus
component with `TYPECHECK_GHC` set to it (`tools/scan-corpus-pmc.rb`;
the tool reads a component's `common` stanzas now, purescript's
default-extensions being in one); the tier runs still found the three
corpus packages that scan had missed, so a typecheck scan is a first
pass, not the record.
EOS
wrap = lambda do |text|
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
File.write(p, (lines[0...s] + [wrap.call(a), "\n", wrap.call(b)] + lines[e..]).join)
puts 'edited CLAUDE.md'
