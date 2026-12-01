# Deleted warning flags

**2 warning flags deleted.**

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

## dodgy-imports

- Deleted: 2026-11-30. `-Wdodgy-imports`, `-Wno-dodgy-imports`,
  `-Werror=dodgy-imports`, `-Wwarn=dodgy-imports`,
  `-Wno-error=dodgy-imports`, `-fwarn-dodgy-imports` and
  `-fno-warn-dodgy-imports` are unrecognised; `Opt_WarnDodgyImports` is gone
  from `GHC.Driver.Flags` and from the `-W` group.
- Now: `TcRnDodgyImports` is an error with no flag. An import item `T(..)`
  with nothing to bring along (GHC-99623: a type synonym, an abstract type,
  an associated type, a class without methods, a namespace wildcard the
  thing lacks) and a `hiding` clause naming what the module does not export
  (GHC-61689) or a constructor, field or method the hidden parent lacks
  (GHC-10237; the codes a plain import's error uses) stop the module.
  Haskell 2010 already made the hiding case an error (report 5.3.1), which
  GHC had relaxed. The constructors, codes and messages stay those of the
  warning.
- Tree: the compiler's `GHC.Data.List.NonEmpty` carried `-Wno-dodgy-imports`
  for hiding `unzip3`, which the bootstrap compiler's base 4.21 does not
  export and the in-tree base 4.23 does; its hiding list now follows the
  base in use through CPP. The libraries built without `-Wall` (base,
  ghc-internal, ghc-boot, ghci, transformers) typecheck clean with the flag
  forced; the rest show no site in the warnings baseline. Hadrian untouched.
- Testsuite: a sweep of the 12,738 sources of the test roots and the haddock
  fixtures with the still-flagged built compiler
  (`-fno-code -w -Wdodgy-imports`, one file at a time; 180 stopped by a
  parse error and 657 by a missing module, so a lower bound) found 14 silent
  sites, each losing the name or the clause: `Prelude hiding (catch)`
  (conc036, ghci015), `hiding (toList)` (T22710),
  `Foreign hiding (unsafePerformIO)` (cg005, ffi005, T4059),
  `Data.Array.ST hiding (castSTUArray)` (T7600_A), `System.IO hiding (try)`
  (the Pixmap.hs of hpc/raytrace and galois_raytrace), `join` in spec001's
  Prelude hiding list, and in nofib `Button(..)` for a synonym (bspt's Init
  and Interpret) and `Data.ByteString.Internal hiding (inlinePerformIO)`
  (reverse-complement). The flag's own tests become `compile_fail` with the
  warning's text as an error: DodgyImports, DodgyImports_hiding,
  DodgyImports04 (GHC-99623), T7167 (GHC-61689), T25983a to T25983g and
  T25984a (GHC-10237), T25901_sub_g and T23570b (`multimod_compile_fail`).
  `dodgy` gets back the `X(..)` import of a data family that the
  unused-imports trim had removed, with a use, since that import is its
  point and is not dodgy. DodgyImports03_helper.hs, orphaned when
  DodgyImports03 went, is deleted. The run found five more tests whose point
  the error preempts: GenCannotDoRep0_0 hid `P`, which GHC.Generics does not
  export, and T25984b hid a constructor `X` that `Bool` lacks beside the
  real `True`, so each drops the bogus name and keeps its deriving errors or
  its hint under test; T23570 imports its associated type as `T` instead of
  `T(..)` and keeps its "add C to the import list" hint; mod120 (`T(..)` of
  an abstract type, the Haskell 98 case) and T25901_sub_a
  (`Proxy (type ..)`) have the error as their subject and take it as their
  output. The suite then passes but for
  tso_and_stack_closures(profthreaded), failing since before this change.
- Corpus: measured from export lists, not by building (`dodgy-corpus.rb` in
  `baselines/dodgy-imports-2026-11-30/`): every import list of the corpus
  sources checked against the `exports:` of `--show-iface` on the interface
  files of the last corpus dist and the built compiler's package database, a
  site under a CPP condition kept only if it survives preprocessing with the
  package's cabal macros. 92 sites in 71 files of 34 packages; the 30 source
  files in the 12 packages the corpus builds are edited
  (optparse-applicative's four copies, acid-state, ShellCheck, shake,
  happstack-server, happstack-server-tls, happstack-fastcgi, sendfile,
  fastcgi, yesod-core, extensible-exceptions, ChasingBottoms) and noted in
  the manifest's `patched` field; the rest sit in benchmarks, example
  programs, packages no root needs, tagsoup's `dead/` and `servant/doc`,
  which the run does not compile. Thirty sites are the old
  `import Prelude hiding (catch)`, most under a `MIN_VERSION_base` guard
  that CPP removes. The strip's `REMOVED_WARNINGS` gains the flag;
  acid-state's and list-tries's cabal files lose `-Wno-dodgy-imports`. The
  tiers then built and tested in 722 s, 1,528 s and 1,315 s of wall time
  (the previous fresh-dist run: 739, 1,311, 1,210), every package passing
  after one more site the check had missed: the live branch of
  extensible-exceptions, selected by a `cpp-options` define that
  `cabal_macros.h` does not carry, hid `blocked` from Control.Exception; the
  check now passes those defines.
- Build: 10m53s, incremental after the flag table changed; no warning above
  the baseline (eight below it are sites of modules the build did not
  recompile). Hand check: `hiding (catch)` on Prelude, `ArgMin(..)`,
  `Bool(X)` and an associated type's `T(..)` are errors under `-w` and
  `-Wwarn` too, GHCi reports and continues, the seven flag spellings draw
  the unrecognised-flag warning, and legitimate hidings
  (`Data.List hiding (sort)`, a bare constructor) compile under `-Wall`.
- Lines: +133 -131 in 64 tracked files; the corpus (34 files, +82 -42) is
  outside the count.
