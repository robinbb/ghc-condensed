#!/usr/bin/env ruby
# frozen_string_literal: true
R = File.expand_path('..', __dir__)
f = File.join(R, 'CLAUDE.md')
t = File.read(f)
anchor = "An unused package is an error by default (`-Wunused-packages`, kept as a\n"
abort 'anchor' unless t.scan(anchor).size == 1
para = <<-'MD'
A record selector applied where it may fail is an error with no flag as
well (GHC-17335 in the desugarer, GHC-86894 in the typechecker): the
selector of a field that not every constructor of its type has, applied
to an argument the pattern-match checker cannot prove is one of the
constructors with the field, passed as a function (`map sel`, ``compare
`on` sel``, `sel . f`, `sel $ x`: an unsaturated selector is always
reported), used through record dot or a selector section, or reached
through a `HasField` constraint solved for such a field, stops the
module, under `-w` too. A use after a match that rules the other
constructors out (`f T1 = 0; f a = x a`, an as-pattern `a@T2{}`, the
`where` of such an equation), at a GADT result type that does, or under
a given `HasField` constraint is accepted. The fix is such a match, or
the selector written out as a total function with an error alternative,
`sel' (C { sel = v }) = v; sel' _ = error "No match in record selector
sel"`, what the selector did at runtime, in the module that uses it (the
corpus's primed helpers; ghc-heap's heap_all matches both closures;
Deps.hs saturates its `on`-composed selectors under the constructors'
as-patterns). A test of a selector's bottom (xmlhtml's `isBottom
(elementTag txt)`) cannot be written here. The checker runs under
`-fno-code`, so `build-warnings/sweep.rb` finds the test-root sites (85
in 11 files, 58 of them ghc-heap's tests; haddock's fixtures typechecked
in a loop, clean), Hadrian's forced `-Wall` makes a full build log the
record for the libraries (Deps.hs alone; Cabal typechecked by hand with
the flag forced, clean, so Hadrian's `-Wno-` for it is gone), and the
corpus, where the flag was in `-Wall` and the tier logs of cabal's
parallel builds carry no warnings, is measured by a build through a
wrapper root whose `ghc` appends `-Wwarn -Wincomplete-record-selectors`
and writes each invocation's cwd and stderr to a file
(`tools/make-wrap-root-irs.rb`, `irs-sites.rb`: 142 sites in 39
files, 16 packages and their copies). A typechecker error stops the
desugarer, so a test with both kinds of site is split (T24891, T24891a).
`typecheck.rb` evaluates a cabal `flag(..)` condition from the plan now
(git-annex's botan), and a compiler column counts a tab as a jump to
the next multiple of 8 (git-annex is tab-indented).

MD
File.write(f, t.sub(anchor, para + anchor))
puts 'CLAUDE.md: paragraph added'
