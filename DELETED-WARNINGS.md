# Deleted warning flags

**4 warning flags deleted.**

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

## operator-whitespace-ext-conflict

- Deleted: 2026-12-01. `-Woperator-whitespace-ext-conflict`,
  `-Wno-operator-whitespace-ext-conflict`,
  `-Werror=operator-whitespace-ext-conflict`,
  `-Wwarn=operator-whitespace-ext-conflict`,
  `-Wno-error=operator-whitespace-ext-conflict`,
  `-fwarn-operator-whitespace-ext-conflict` and
  `-fno-warn-operator-whitespace-ext-conflict` are unrecognised;
  `Opt_WarnOperatorWhitespaceExtConflict` is gone from `GHC.Driver.Flags`
  and from the default set.
- Now: the diagnostic, renamed `PsErrOperatorWhitespaceExtConflict`
  (GHC-47082, the warning's code), is an error with no flag and covers two
  more spellings. A prefix `$` or `$$` without TemplateHaskell, a prefix
  `%` without LinearTypes or Modifiers and, new here, a prefix `.`
  (`(.f)`) or a tight infix `.` (`f.g`) without OverloadedRecordDot stop
  the module. The lexer still returns the operator token, so parsing goes
  on and every site is reported at once (`errExtConflict` in
  `GHC.Parser.Lexer`); the `.` cases are the two `varsym` branches that
  returned `ITdot` silently. `-Woperator-whitespace` is unchanged and
  still exempts `.`. The message keeps the warning's wording ("would
  denote ... were the ... extension enabled"); the tight infix case
  suggests whitespace around the dot.
- Measured first, without a build: `lexdots` in
  `baselines/operator-whitespace-dot-2026-12-01/` lexes every tracked
  source with the built compiler's `ghc` library and the
  OverloadedRecordDot bit forced on, so the sites are exactly the `ITproj`
  tokens; `fix-dots.rb` there inserts the spaces from that list and shifts
  the columns of the expectation files that point at an edited line. 1,193
  sites in 371 files outside modules that already enable the extension
  (1,475 more sit in such modules, yamlet and the extension's own tests);
  a first pass that skipped fixture directories case-insensitively missed
  the 180 under module directories named `Data`, which the build found.
  Prefix `%`, `$` and `$$` outside TemplateHaskell tests that get the flag
  from `all.T`: none in compiled code.
- Tree: 307 sites in 112 files take spaces, `f . g`, `(. f)` and
  `forall a. (..)`: nofib 152 in 46 files, the compiler 33 in 19,
  ghc-internal 17 in 6 (RULES and `forall b.(..)` types in
  `GHC.Internal.List`, `GHC.Internal.Data.OldList` and
  `GHC.Internal.Base`), array's and pretty's test suites 18 in 2,
  `ghc/GHCi/UI.hs` 4, unix 3, bytestring 3, os-string 1, ghci, ghc-pkg,
  binary and haskeline 6. Win32's four sites in `DebugApi.hsc` stay, the
  library being unbuildable here. The generated parsers and lexers of the
  build root have no site. Hadrian untouched.
- Testsuite: 70 sites in 28 sources take spaces, one expectation
  (T5853.stderr) its shifted columns, and rittri's `\($x)` becomes
  `\($ x)`. T18834a, the flag's own test, becomes `compile_fail` with its
  three warnings as errors; ParserNoTH1 and ParserNoTH2 keep their parse
  error and gain the error where the warning was, the parse error first
  (two errors at one span print in reverse order of insertion into the
  error bag); LinearNoExt gains it after its linear-types error.
  ModifiersNoExt, whose `%()` is the first token after the import list,
  shows the new error alone: the dependency scan (`parseHeaderImports` in
  `GHC.Parser.Header`) lexes that one token past the imports, throws any
  error it finds and never reaches the parse that reported the parse error
  before, a limit every error on that token has. NumericUnderscoresFail1
  gives its two spellings with a dot against an underscore to
  NumericUnderscoresFail1b, where the new error is their output, and its
  remaining positions move up; OpWsDot (parser/should_fail) shows the two
  dot cases. T7253's GHCi script spells its RULES composition with spaces.
  The suite then passes but for tso_and_stack_closures(profthreaded),
  failing since before this change.
- Corpus: 644 sites in 189 files of 54 manifest packages (brick 116, lens
  100, hledger-lib 89, swagger2 53, list-tries 39, Chart 26, encoding 24,
  hledger 22, happy-lib 16, hledger-ui 15, vty-unix and linear 12, Glob,
  control-monad-free and 40 more), each noted in the manifest's `patched`
  field, and the same edits in 69 files of 26 vendored copies under
  `projects/*/vendored/`. Fixture
  directories (haskell-src-exts's parser examples above all), the Cabal
  templates and unbuilt siblings are left alone. The strip's
  `REMOVED_WARNINGS` gains the flag. network-uri's CHANGELOGs mention the
  flag as history and stay. On a fresh dist the tiers then built and tested
  in 789 s, 1,509 s and 1,417 s of wall time (the previous fresh-dist run:
  722, 1,528, 1,315), every package passing.
- Build: 5m49s to the first library failure (the 180 sites under `Data`
  directories), then 7m19s incremental and clean; no warning above the
  baseline (three below it are modules the build did not recompile).
  Hand check: `f.g`, `(.f)`, `$x` and `%1` are errors under `-w` and
  `-Wwarn` too, all sites of a module reported at once; under
  OverloadedRecordDot, TemplateHaskell and LinearTypes the same spellings
  compile and a record-dot program runs; `f . g`, `(. f)`, `f. g`, `f $ x`
  and `1 % 2` pass `-Wall` clean; the seven flag spellings draw the
  unrecognised-flag warning; GHCi reports the error and keeps its session.
  Testsuite 8m01s of test time, 11 minutes of wall time.

## unrecognised-warning-flags

- Deleted: 2026-12-01. `-Wunrecognised-warning-flags`,
  `-Wno-unrecognised-warning-flags`, `-Werror=unrecognised-warning-flags`,
  `-Wwarn=unrecognised-warning-flags`,
  `-Wno-error=unrecognised-warning-flags`,
  `-fwarn-unrecognised-warning-flags` and
  `-fno-warn-unrecognised-warning-flags` are unrecognised, and say so;
  `Opt_WarnUnrecognisedWarningFlags` is gone from `GHC.Driver.Flags` and
  from the default set.
- Now: `DriverUnrecognisedFlag` (GHC-93741) is an error with no flag,
  `ErrorWithoutFlag` in `GHC.Driver.Errors.Ppr`, emitted unconditionally
  by `customOrUnrecognisedWarningAction` in `GHC.Driver.Session`, which
  used to consult the flag first: a stale `-Wno-...` on the command line,
  in a cabal file or in an `OPTIONS_GHC` pragma stops the compilation. A
  `-Wx-...` category name is always recognised. The constructor, code and
  message are unchanged.
- Tree: the compiler's `GHC.Data.Bag` and `GHC.HsToCore.Match.Constructor`
  lose the flag from the pragma that silences `x-data-list-nonempty-unzip`
  for old bootstrap compilers; text's RealFloat module and three of its
  tests lose a pragma that held only this flag; ghc-internal's `GHC.List`
  haddock comments no longer recommend it beside `-Wno-x-partial`. Hadrian
  untouched, the warnings baseline unaffected (the tree passes no deleted
  flag).
- Testsuite: T11429a becomes `compile_fail`, its `-Wfoobar` warning now
  the error; T12056a, which showed `-w` silencing the warning for `-Wfoo
  -Wbar`, becomes `compile_fail` showing that `-w` does not silence the
  error and both flags are reported; T11429b (the flag off), T11429c
  (`-Werror` on it) and T21682 (`-Werror=` on it) go, their point gone with
  the flag. The suite then passes but for
  tso_and_stack_closures(profthreaded), failing since before this change.
- Corpus: the strip's `REMOVED_WARNINGS` grows from the three deleted
  warning flags to ten, adding the warning flags that went with deleted
  extensions (`star-is-type`, `star-binder`, `implicit-prelude`,
  `monomorphism-restriction`, `data-kinds-tc`,
  `alternative-layout-rule-transitional`) and this one. Applied to the
  manifest paths and the vendored copies it removes 69 flag occurrences
  from 65 files (47 cabal files) in 54 units: `-Wno-star-is-type` 42
  (adjunctions, bifunctors, contravariant, constraints, profunctors,
  reflection, th-abstraction and the rest of that family),
  `-Wno-unrecognised-warning-flags` 14, implicit-prelude 9,
  monomorphism-restriction 3 (purescript), and the `-Werror=unused-imports`
  of the generated haddock-library-tests wrapper. Those were the 39
  packages whose every compile began with the unrecognised-flag warning in
  the last corpus run. `.ghci` files, Makefiles, comments and unbuilt
  examples that still name old spellings are left, since nothing compiles
  them. Nine cabal files that had come out CRLF are LF again, as at HEAD.
  One site no strip reaches: alex's own lexer is generated at build time
  by the alex on the PATH (alex cannot be its own build tool), whose output
  carries `{-# OPTIONS_GHC -fno-warn-unused-imports #-}`, a warning before
  and an error now, which stopped alex and, behind it, hakyll and typst in
  tier 2. The corpus compiler wrapper (`lib/ghcwrap.rb`), which already
  trims the unused template imports of generated modules, now also drops
  a removed warning flag from a generated module's pragma and compiles
  again (`HEALED` codes 66111, 38856, 93741; only files alex or happy
  wrote). CLAUDE.md notes it beside the import trimming. With that, tier 1
  built and tested in 758 s on a fresh dist, tier 3 in 1,529 s (the
  previous fresh-dist run: 722 and 1,417); tier 2 took four runs: the
  fresh one stopped at alex after 1,094 s, two warm reruns hit the cabal
  configure-step race (HUnit and replace-megaparsec, then hashtables,
  each building alone on `--only`), and the last, warm, passed in 952 s
  (previously 1,509 s fresh). Every package passes; no log of the new dist
  carries GHC-93741.
- Build: 11m18s incremental and clean, no warning above the baseline. Hand
  check: `-Wfoo`, `-Wno-unrecognised-warning-flags` and `-Wno-star-is-type`
  on the command line and `-Wno-foo` in an OPTIONS_GHC pragma are errors,
  the pragma one at the pragma's position; `-Wno-x-partial` and a made-up
  `-Wx-custom` pass; GHCi reports `:set -Wfoo` and keeps its session.
  Testsuite 7m33s of test time, 10 minutes of wall time.
