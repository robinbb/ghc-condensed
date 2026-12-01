# Deleted warning flags

**1 warning flag deleted.**

Beside the language extensions
([DELETED-EXTENSIONS.md](DELETED-EXTENSIONS.md)) this fork deletes warning
flags: the flag disappears from the compiler in every spelling, the
diagnostic becomes an error (or, where an error would not fail the build, a
warning no flag controls), and the tree, the testsuite and the external
package corpus are made clean in the same change. Each entry gives the
diagnostic codes, what became of them, the sites the change touched, and
what a later edit has to live with.

## unused-imports

- Deleted: 2026-11-30. `-Wunused-imports`, `-Wno-unused-imports`,
  `-Werror=unused-imports`, `-Wwarn=unused-imports`,
  `-Wno-error=unused-imports`, `-fwarn-unused-imports` and
  `-fno-warn-unused-imports` are unrecognised; `Opt_WarnUnusedImports` is
  gone from `GHC.Driver.Flags` and from the `-W` group.
- Now: `TcRnUnusedImport` (GHC-66111, a whole import redundant; GHC-38856,
  listed names redundant) is an error with no flag: a module with an unused
  import does not compile, under `-w` and `-Wwarn` too. `import M ()` and
  `import Prelude hiding (...)` are never reported, as before.
  `DriverUnnecessarySourceImports`, a `{-# SOURCE #-}` import no import
  cycle needs, shared the flag; it is a warning no flag controls, since it
  is only logged by `--make` and would not fail the build as an error.
- Generated modules: the Paths and PackageInfo modules of Cabal, Hadrian's
  fix-up and the corpus wrapper turn OverloadedStrings and OverloadedLists
  off in the module (`{-# LANGUAGE NoOverloadedStrings #-}`,
  `NoOverloadedLists`) instead of importing `fromString` and silencing the
  warning.
- Tree: the Hadrian `-Wno-unused-imports` arguments of fourteen stage 1
  packages, the pragmas of nine modules and the fields of six cabal files
  went; the imports themselves were trimmed with `prelude-imports/unused.rb`
  from typechecks of the exposed libraries and from the build: 15 compiler
  modules, 408 library files, 189 files under `utils/` (the haddock test
  fixtures among them), 161 nofib files. Two includes needed `#ifdef`
  guards: os-string's `Common.hs`, whose Windows inclusion alone uses
  `const` and `BS8`, and directory's `Windows.hsc`, whose rebindable block
  moved under its platform conditional. `GHC.Driver.MakeSem`'s `guard`
  import moved under its wasm and JavaScript conditional. alex writes
  `{-# OPTIONS_GHC -fno-warn-unused-imports #-}` into every lexer, an
  unrecognised flag now, which Hadrian's `dropUnusedTemplateImports`
  deletes with the unused template imports.
- Testsuite: seventeen rounds of trim and rerun over the whole suite, from
  1,389 unexpected failures to one pre-existing profiling failure and
  eight compile-time allocation changes listed in the commit; 1,294
  sources edited, 135 expectations changed and 16 added, 17 should_fail
  tests converted from `compile` to `compile_fail` where the program is now
  rejected, 10 files deleted. An import that a test exists to show (a dodgy
  or list-less import, an unsafe module under Safe Haskell, a shadowed name,
  a hole-fit supplier, a recompilation edge) stays and gets a use, since GHC
  credits a name to a whole import of any module before a listed one
  (`bestImport`), or becomes `import M ()` where Safe Haskell or the module
  graph is all that matters. Four tests could not survive: DodgyImports02,
  DodgyImports03 and the two T25901 wildcard tests held several imports of
  one module or a wildcard matching nothing, which is an unused import whose
  error silences the warning they showed; with the last two went GHC-52986
  (`DodgyImportsWildcard`, retired as `Outdated`, its constructor and
  printer removed), since a wildcard matching nothing can no longer be shown
  as anything but the error.
  overloadedrecfldsfail06, which showed unused duplicate-field imports
  together with two ambiguous record updates, keeps the imports (now
  errors, which stop the module before the typechecker) and hands the
  updates to overloadedrecfldsfail06b, so GHC-02256 keeps a test.
- Corpus: 6,634 sites measured at the start, 2,976 files in 129 package
  directories edited over twelve rounds until every tier builds; the
  haskell-src-meta and persistent edits were not needed, since no
  constructor changed. On a fresh dist the tiers build and test in 739 s,
  1,311 s and 1,210 s of wall time (the previous run: 712, 1,534, 1,259).
  alex's test Makefile takes alex from PATH, where the nix one comes first
  and still writes the pragma of the removed flag into every test lexer,
  so the manifest hands the tests the built alex through `ALEX`; two
  shakespeare specs quote CRLF text that must come from the file itself,
  so they carry `eol=crlf` in `.gitattributes` (they were CRLF on disk and
  LF in git, a latent mismatch). Two upstream habits need an edit under the
  error: a file `#include`d under several configurations (bitvec's
  `Internal.hs`,
  os-string's test `Common.hs`) imports what only one configuration uses,
  and GHC does not count a record field used inside a Template Haskell
  quotation as a use of its import (ShellCheck's `stdArgs { maxSuccess = 1
  }` in `[| ... |]`), so the field has to be used outside the quotation. The
  corpus strip (`external-packages/lib/strip.rb`, `REMOVED_WARNINGS`) drops
  the flag's spellings from OPTIONS pragmas and cabal `ghc-options`.
- Build: the warnings baseline loses the two STM sites, which were this
  warning; the clean build otherwise matches it apart from twelve stage-0
  sites (genprimopcode, haskeline, lint-notes, changelog-d,
  deriveConstants), pre-existing and out of the baseline by rule.
- Lines: +3,358 -7,149 in 2,255 tracked files, and 2,642 lines in new
  files: the three tools under `prelude-imports/` (758), the new
  overloadedrecfldsfail06b test, and the expectations of rn011 and rn012
  (1,797), whose hundreds of `{-# SOURCE #-}` imports of one module each
  now draw the flagless warning. Hadrian (4 files, +58 -25) and the corpus
  (2,976 files, +2,050 -7,159) are outside the count.
