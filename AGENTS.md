# Working in ghc-condensed

This is a fork of GHC (fork point 3d326d7d28, in-tree version 10.1) that
deletes language extensions one or a few at a time: the flag disappears from
the compiler, its behaviour is hard-coded on or off, and the tests, the
documentation and the external package corpus are adjusted in the same
commit. Upstream GHC will never be merged again and nothing goes upstream,
so edits to the libraries are ordinary commits.

Read first:

- `DELETED-EXTENSIONS.md`: every deletion so far, and at its top the meaning
  of each field of an entry. `DELETED-WARNINGS.md`: the warning flags
  deleted the same way, their diagnostics hard-coded as errors.
- `README.md`, section "Nix": the build environment, the testsuite and the
  warnings comparison.
- `external-packages/README.md`: the corpus driver, its tiers and policies.
- `git log`: each removal commit's message is the detailed record of what
  that removal touched and why. Follow their shape for the next one.

## Ground rules

- Do not start a Hadrian build, a testsuite run or a corpus run unless
  asked. Make the change, say what is unverified and which checks a later
  build needs, and wait; the user batches several changes per build.
- When asked to build and test, run the whole set unless told otherwise:
  build, warnings comparison, a hand check with small programs, the
  testsuite, and corpus tiers 1 to 3 with their timings.
- Commit only when asked. Write the commit message in the style of the
  previous removal commits: behaviour, compiler sites, docs, testsuite,
  corpus, `DELETED-EXTENSIONS.md`, each in its own paragraph.
- Every removal adds an entry to `DELETED-EXTENSIONS.md` (a warning flag's
  to `DELETED-WARNINGS.md`) and bumps the count at its top. The Notes field
  is three lines at most. The Lines field counts `git diff --numstat` over
  the whole tree except `hadrian/`, `external-packages/` and that file;
  remove stray build artifacts before counting. A flag's entry goes at the
  end of the deletions, before the `## Changed defaults` heading, and the
  file's headers are listed after the edit: an append had put 21 entries
  after that heading, and the pattern-namespace edit of 2026-12-14 replaced
  486 lines of the file, both repaired in the tabs commit.
- The Stability field comes from GHC proposal 669 (Categorization of
  Language Extensions); for an Uncategorized extension add the user's guide
  `:status:` or say it has none. The other references are the GHC2021 and
  GHC2024 edition proposals (380 and 613) and the extension lifecycle
  framework (601).
- Decisions already taken, not to be reopened: RecursiveDo is hard-coded off
  (it was first done on and reverted); OverloadedStrings was withdrawn after
  measuring its blast radius; Elm was dropped from the corpus; stage-0
  warnings stay out of the baseline and the sources stay unfixed;
  MonomorphismRestriction stays hard-coded off (decided 2026-11-28 with the
  blast radius known: 44 corpus packages and the in-tree test suites carry
  annotations, and each new harness brings more), so a binding that
  generalises into ambiguity gets a signature or an annotation, as a corpus
  patch or an in-tree edit, never a reconsideration. The pattern-match
  checker never approximates (decided 2026-12-09): a match over
  `-fmax-pmcheck-models` is an error, not a throttled check, and the default
  limit is 10,000, measured the same day. The COMPLETE pragma stays (decided
  2026-12-28), though nothing outside the testsuite uses one.
- No commit while any test has gone from working to broken, unless the user
  explicitly permits that commit (2026-12-15). Before every commit, compare
  each test's state with the previous commit's, the corpus's included: a
  known-failure row must fail for its recorded reason, so read the test log
  of every expected-failure root, not only `check.rb`'s verdict.

## Layout facts

- `tools/` holds the scripts of the measurements and rewrites (the site
  scanners, the fixers, the wrapper roots, `hie-sites/`, `xp-text-fix/`);
  they write their outputs into `_build-work/`, which is ignored and which
  `git clean -xdf` removes. They lived in `_build-work/` until 2026-12-16,
  so earlier commit messages cite them there. `TODO.md` is tracked since the
  same day.
- The 28 library submodules, nofib, `utils/hpc` and `utils/hsc2hs` are
  absorbed into the tree as plain directories; only `gmp-tarballs` and
  `libffi-clib` remain submodules. Absorbing another directory means
  extending the skip lists of the testsuite linters:
  `testsuite/tests/linters/Makefile`, `regex-linters/check-cpp.py` beside
  it, and `linters/lint-notes/Main.hs` (which reads `git ls-tree HEAD`, not
  the working tree).
- nofib is a testsuite root: `hadrian/build test` runs its 146 programs
  (about 20 seconds) from the `all.T` beside each, which
  `nofib/make-tests.rb` generates from the program's Makefile and files;
  rerun it after changing either, and run `--test-root-dirs=nofib` to run
  nofib alone. The parallel package's modules live in `nofib/nofib-common`.
  Its harnesses, the other modes' files and the programs no test ran are
  gone (2026-12-18; see `nofib/README.md`, "Testsuite").
- `changelog.d` entries need upstream MR and issue numbers, which fork
  changes do not have, so the fork adds none. A library API change goes in
  that library's `changelog.md` under the in-tree version.
- The compiler is built with GHC2024. Stage 0 is everything the bootstrap
  compiler builds: the stage 1 compiler itself, its library dependencies and
  the build utilities. The bootstrap compiler still has every extension, and
  gets the removed ones back through `stage0Ghc ? arg "-X..."` in
  `hadrian/src/Settings/Packages.hs` wherever a stage 0 module needs one.
  Changing that file rebuilds all of stage 0 (about 19 minutes). Hadrian
  itself is built by cabal from `hadrian/cabal.project`, which also compiles
  `libraries/ghc-platform` and `utils/ghc-toolchain` with the bootstrap
  compiler: a removed extension those sources use needs a `package` stanza
  with `ghc-options: -X...` there as well, or `hadrian/build` fails before
  any stage is built; configure compiles ghc-toolchain with the bootstrap
  compiler as well (`m4/ghc_toolchain.m4`), with the same flags, which the
  first configure since the LambdaCase removal, for the bootstrap move of
  2026-12-14, found missing.
- Extension strips apply only to what Hadrian compiles: the compiler, the
  libraries including `Cabal-syntax` and `Cabal` (Cabal validates
  `other-extensions` against the compiler), the testsuite. Never
  cabal-install, benchmarks, test fixtures, or `hadrian/` itself, whose
  sources are bootstrap-compiled and keep their pragmas. `Win32` is
  Windows-only, unbuildable here, and has not been kept in step.
- happy writes a LANGUAGE pragma for each of MagicHash, BangPatterns,
  TypeSynonymInstances, FlexibleInstances, PatternGuards, NoStrictData,
  UnboxedTuples and PartialTypeSignatures at the top of every parser it
  generates, and the compiler's two parsers are compiled by the stage 0
  compiler, which rejects a removed name. `dropRemovedPragmas` in
  `hadrian/src/Rules/Generate.hs` deletes the removed ones after happy runs,
  and the corpus's two happy-lib copies carry the same deletion in their
  `langExtsToInject`; removing another name from that list means extending
  both. alex and happy also write a fixed block of imports into every lexer
  and parser, and an unused import is an error here:
  `dropUnusedTemplateImports` beside it holds, per generator and generated
  file, the lines the build reported unused and alex's
  `-fno-warn-unused-imports` pragma line (delete the generated file for the
  table to apply). The corpus copies of alex and happy write only the
  imports and definitions a lexer or parser uses (2026-12-22, their
  `Prune` modules), and happy's `%token.complete`, a fork directive,
  leaves out the wildcard alternative of the token case for a grammar
  whose token patterns cover every token (purescript's CST parser; a
  redundant match is an error), so the corpus repairs no generated module:
  the ghc wrapper that did is gone, and `lib/ghcbin.rb` links the
  compiler's tools into the dist. A corpus package that runs happy at
  build time must name it in
  `build-tool-depends`, or cabal takes the unpatched happy on the nix PATH
  (alex's cabal file carries the field). alex injects only CPP and
  MagicHash.

## Building and testing

Inside `nix develop`; the build root in use is `_build`:

```
hadrian/build -j > build.log 2>&1
ruby build-warnings/warnings.rb compare build-warnings/baseline.txt \
    build.log
hadrian/build test -j --summary=_build/testsuite_summary.txt
hadrian/build test ... --test-accept --only="T1 T2"
ruby external-packages/check.rb --tier N
```

- The default compiler is fully static, linked against musl, since
  2026-12-31: Hadrian's default flavour is `default+late_ccs+fully_static`
  (`userDefaultFlavour` in `hadrian/src/UserSettings.hs`). The glibc build,
  the default before, has the shared libraries, libdw and SDL2 that the
  static one lacks. It lives in the worktree `../ghc-condensed-glibc`:
  `nix develop .#glibc`, the flavour `default+late_ccs`, the root
  `_build-lateccs`. A checkout is configured for one of the two only.
- The glibc build alone covers the tests that need a shared library, twelve
  of cabal-testsuite's among them: say so when a change touches dynamic
  linking or code that only glibc compiles, and offer to run it.
- `_build-lateccs` in an entry below, or in a script under `tools/`, is the
  glibc build's root: write `_build` for the default one, unless the text is
  about a shared library (`tools/asm-diff.rb`'s libHSghc).
- The reference times, on this 28-core machine, each build from an empty
  root and each corpus on a fresh dist, with nothing unexpected:

  | Step                        | Static    | glibc      |
  | --------------------------- | --------- | ---------- |
  | Date                        | see below | 2026-12-31 |
  | Boot and configure          | 8 s       | 9 s        |
  | Build                       | 1,015 s   | 1,275 s    |
  | Testsuite                   | 548 s     | 606 s      |
  | Expected passes             | 11,631    | 11,741     |
  | Expected failures           | 108       | 104        |
  | Fragile                     | 40        | 32         |
  | Corpus tier 1               | 821 s     | 902 s      |
  | Corpus tier 2               | 1,015 s   | 1,227 s    |
  | Corpus tier 3               | 356 s     | 454 s      |

  The static corpus ran on 2026-12-30, the other static steps on 2026-12-31.
  A build from an empty root shows about 84 stage-0 warnings above the
  baseline with either compiler; they are pre-existing.
- A clean glibc build (`git clean -xdf`, `./boot && configure_ghc`, the
  build) took 1,168 s on 2026-12-16: 11 s to boot and configure, 1,157 s to
  build. The testsuite took 593 s (11,781 expected passes, 107 expected
  failures, 36 fragile, nothing unexpected), and the corpus tiers on the
  fresh dist 724 s, 960 s and 1,443 s with no unexpected result; tier 2 is a
  rerun on the warm dist after a cabal-testsuite hang (below, fixed
  2026-12-18), its fresh builds took 631 s. The table above replaces these
  as the reference. Hadrian exits 1 on any unexpected failure. Use
  `--keep-going` after a typechecker change so every independent failure
  shows in one pass.
- Spell `--skip-test=` out: `--skip=` is ambiguous with `--skip-perf` and
  `--skip-depends`. Pass `--build-root` consistently; the flavour is cached
  per root and the wrong one is silently reused. Pass `--summary` too:
  without it the driver writes `testsuite_summary.txt` into the repo root.
- After changing an interface-format `Binary` instance (anything stored in
  `.hi` files: `GHC.Iface.Syntax`, `FieldLabel`, and so on) wipe
  `_build-lateccs/stage1` first. Stale `.hi` files pass the version check
  and then panic with `Ix{Int}.index: Index ... out of range`. Likewise
  after making an existing binder a known-key name (a new entry in
  `knownKeyTable`): the recompilation check reads the old interface into
  the name cache, the binder reuses that Name without its key, and the
  known-key bit is not part of the fingerprint, so no dependent recompiles;
  only a wiped `stage1` writes the key (the IP method `ip`, 2026-12-23,
  whose read then pushed a spurious call-stack frame).
- A new bootstrap compiler (`bootghc` in `flake.nix`) needs `./boot &&
  configure_ghc` again, since `hadrian/cfg/system.config` records the old
  compiler's path, and the build root's `hadrian/.shake.database`, `stage0/`
  and `stageBoot/` deleted: a Hadrian rebuilt by the new compiler cannot
  decode the old database (`Data.Binary.Get.runGet ... not enough bytes`),
  the stage-0 and stage-boot package databases hold the old bootstrap's
  packages, which beside the new one's global database are two of each ("No
  (or multiple) GHC rts package is registered"), and the whole root rebuilds
  anyway, every generated parser and lexer included, so a fix-up table
  regression that a stale object hid shows then: the unused-top-binds commit
  had dropped the wildcard entry for `happyDontSeq`'s argument, which hpc's
  parser, a module without an export list that keeps the dead binding, needs
  (restored 2026-12-14). A toolchain change also strands the binaries a
  corpus test suite keeps in the source tree: shake's
  `external-packages/shake/output/` holds helper programs its own build
  database considers up to date, linked against the old glibc, which
  fsatrace's preload from the new one refuses (`GLIBC_ABI_DT_X86_64_PLT not
  found`); delete the directory and rerun `check.rb --tier 1 --only shake`;
  the rebuilt helper then showed what the stale binary had hidden since the
  incomplete-patterns removal, a lambda `\(a:rg)` and a `case` on a
  character without a catch-all in the source the test writes
  (Test/Command.hs), both total now. Done 2026-12-14 for 9.12.2 to 9.14.1.
- Warnings: compare the log of a plain build, never of a `test` run
  (haddock's typecheck-only pass adds about 76 selector warnings). When
  stage 0 rebuilt, pre-existing stage-0 sites appear above the baseline, 70
  in 32 entries after a clean build (2026-12-16): report them as
  pre-existing and move on. Refresh the baseline with `warnings.rb
  extract` only when a change is meant to alter it, and say so in the
  commit.
- The testsuite comparison collapses all whitespace before comparing, so the
  `diff -uw` it prints never fails on blank lines or re-wrapping: look for
  shifted line numbers and real text. `--test-accept --only=...` rewrites
  the expected files with the raw actual output.
- Performance metrics are saved to git notes (`refs/notes/perf`) only when
  the working tree is clean, so a run on a dirty tree compares against the
  last clean-tree run. A `Metric Increase:` or `Metric Decrease:` block (one
  test per line) is read from HEAD's commit message only, so it must be
  committed before the suite runs. Size metrics named `*_dir` sit 6 to 17
  percent above the baseline because of the flavour's profiling objects;
  `*_so` is unchanged. A residency metric that was stable to 0.1 percent and
  then jumps is a leak, not noise. The compiler the testsuite measures is
  `_build-lateccs/stage1/bin/ghc`, built against the stage-1 libraries, so
  a change to ghc-internal's code shows in compile-time metrics: binding a
  call stack with `withDict` cost T9198 18 percent until its evidence was
  made canonical (2026-12-23, (WD7) in Note [withDict]). A library change
  reaches that compiler only once its modules recompile, which a new
  compiler binary does not trigger: wipe `stage1` to measure it.
- `RestartEventLogging(threaded1)` fails occasionally with an RTS assertion
  in `rts/Stats.c`; rerun before believing it.
- The `codes` test (`testsuite/tests/diagnostic-codes`) insists that every
  live diagnostic code has a test and every retired one is marked `Outdated`
  in `GHC.Types.Error.Codes`. After deleting tests, grep their stderr files
  for `[GHC-nnnnn]` and check each code still has a test.
- The haddock html and hoogle accept via `make` leaves two 15 MB runner
  binaries in `testsuite/tests/haddock/haddock_testsuite`; delete them.
  Compiling testsuite sources in place leaves untracked dump files that `git
  add -A` would commit. Check `git status` before counting lines.

### Cheap check before a build

Copy the edited compiler modules into a scratch directory as a home unit and
typecheck them against the built compiler's `ghc` package:

```
_build/stage1/bin/ghc --make -fno-code -package ghc -XGHC2024 \
    -Wall \
    -i<dir> -Icompiler -Irts/include \
    -I_build/stage1/compiler/build \
    -I_build/stage1/rts/build/include <dir>/*.hs
```

Rewrite `{-# SOURCE #-}` imports as plain imports unless the boot file is in
the set; diagnostic modules need `GHC/Types/Error/Codes.hs` with them; a
module that calls a changed signature goes in the same set as the
definition. It cannot cover AST changes, since the copies' types differ from
the package's, and it has caught indentation slips and stale variables that
no grep showed. For a grammar change, the nix store's `happy` and `alex`
regenerate the parser and lexer for the same check.

### Corpus

- Run the tiers as three invocations, `--tier 1`, `--tier 2`, `--tier 3`, on
  a fresh dist, one step at a time, nothing else running. `--all` builds the
  tier 3 project alone, so its timings compare with nothing. `--tier N`
  builds tiers 1 to N but tests tier N's roots only (since 2026-12-25; it
  had rerun every lower tier's suites), so a tier 2 or 3 time from before
  then includes the lower tiers' tests.
- Report the tier 1 to 3 build and test timings against the previous
  fresh-dist run, recorded in the table of "Building and testing"
  (2026-12-31) or in a later removal commit's message, whichever is newer. A
  figure far off means a step did not run as expected. Test steps on a fresh
  dist are slower than on a warm one because each `cabal test` reconfigures.
- Known failures are recorded in `manifest.yaml` (`expected:`). A "Failed to
  build X ... during the configure step" with no compile error is a cabal
  parallel-reconfigure race: rerun with `--only X` before believing it.
  alex's two suites race in a shared directory once in a while for the same
  reason. A `blocked` row counts as expected to `check.rb`, so a failing
  dependency outside the manifest hides behind the roots it blocks (rere, a
  private copy of the cabal project, broken by the unused-top-binds rewrite
  of 2026-12-13 and found by the same day's deprecated-flags run): read each
  project's `build finished` line, whose `N failed` counts it, and rerun
  `--only <root>` for a blocked root to see the error.
- A test suite that does not compile is NOBUILD in `check.rb`, which only
  `expected: test-build-failure` covers; `test-failure` and `flaky` mean it
  compiles and then fails (2026-12-15). Before, those entries also covered a
  suite that stopped compiling, and hid three such breaks: bytestring's
  tests (an identity rewrite valid in one CPP configuration only),
  attoparsec's and http-client-tls's (do-bind and record-update errors in
  test code), and containers-tests and haddock-library-tests had never
  compiled here at all. Anything put between cabal and the compiler must
  pass stdin through: from 2026-11-30 the corpus `ghc` wrapper (gone since
  2026-12-22) closed it, every GHCi session cabal-testsuite's harness
  drives died at once, and the crash read as that root's known test
  failure for two weeks.
- cabal-testsuite's fixtures and `.test.hs` drivers are compiled by this
  compiler at test time (the drivers in GHCi sessions), so every flagless
  error reaches them, and they are no tree file the build or the sweep sees:
  the harness is the measurement
  (`check.rb --tier 2 --only cabal-install,cabal-testsuite`, about two
  minutes; cabal-install builds the `cabal` it runs). `tools/cts-sites.rb`
  maps a run's errors back to the fixture files, `cts-fix.rb` fixes the
  mechanical shapes and `cts-unused-pkgs.rb` the unused packages. An unused
  import of a fixture's own module, or a package's only import, is trimmed
  to an empty import, never deleted: `import M ()` keeps the module graph
  and the package use a test may be about (MonitorCabalFiles' `import P` was
  the failure its broken cabal file must show), as `--home-empty` does for
  the testsuite; an unused import of a library module goes. A dependency
  that only fills a Backpack signature is imported empty (`import H ()`;
  bkpcabal01, T5634). A golden output can record a source line (SetupHooks'
  `rulesSrcLoc`), so an inserted import moves it. The tests that needed an
  external site are gone (2026-12-16, the user's choice: tests run without
  network access): the two that cloned a git repository from GitHub
  (postCheckoutCommand, CleanSourceRepositoryPackage) and the three that
  imported a stackage.org cabal.config (ProjectImport's
  DedupUsingConfigFromSimple, DedupUsingConfigFromComplex and
  UntrimmedImport), and in cabal-install's own suites the unit tests' git
  clone of zlib and integration-tests2's `cabal update` and haddock-project
  test. The harness stops each test's `ghc --interactive` server with SIGINT
  to the process group, which GHCi swallows; a process between them that
  dies of it leaves GHCi's stderr a pipe without a reader, and GHCi
  re-reported each failed write forever, an orphan holding the harness's
  output pipe that grew without bound (49, 27, 30 and 13 GB between
  2026-12-15 and 2026-12-18) and ignored SIGTERM. Fixed in GHCi's exception
  handler, which writes once and exits 1 on EPIPE (test GhciBrokenStderr),
  and the corpus wrapper then replaced itself with the compiler for
  `--interactive` (7a39d6aaa8; the dist's `ghc` execs the compiler since
  2026-12-22). A test row's log in `dist/*/logs` is overwritten by the next
  run of that root: read the tier's console log before rerunning, as it
  names a configure-step race.
- `dist/` grows by one directory per compiler build. `check.rb --clean`
  removes the other compilers' dists but then runs a tier; to clean alone,
  ask for the present one's name with
  `ruby -Iexternal-packages/lib -rdist -e 'puts Dist.key("_build")'`
  and remove the rest. The name covers the libraries as well as the compiler
  since 2026-12-27, so an rts-only change gets a fresh dist too.
- The package sources are in the tree since 2026-11-30 (a pristine commit,
  then the fork's edits; `external-packages/upstream.txt` records each
  directory's origin), so `rg` and `git grep` see them and a change to a
  package is an ordinary commit. The corpus holds only what its build
  and tests use (pruned 2026-12-18 from an access-time measurement:
  unbuilt packages, stanzas, examples, documents and the CPP branches no
  supported compiler takes; `external-packages/README.md`, "What is
  committed"), so a grep hit is live code, and a newly fetched package
  arrives whole until it is pruned the same way.
- `add.rb --fetch` ends by rewriting the imports of what it fetched: the
  Prelude preamble and the block of rebindable names (`imports.rb insert`,
  `insert --supplement`, a `check.rb --all --no-tests
  --ghc-options=-ddump-minimal-imports` build, `collect`, `collect
  --homes`, then `whole.rb convert`, which puts `import Prelude` in place of
  the lists), so it needs `--build-root` and a compiler; `--no-rewrite` skips
  it. The modules a package compiled with NoImplicitPrelude or
  RebindableSyntax are recorded before the strip removes the pragma
  (`no-implicit-prelude.txt`; the RebindableSyntax ones, which get no block,
  also in `rebindable-syntax.txt`), since the tool cannot tell them apart
  afterwards; only a pragma or cabal field counts, not a comment. The pass
  edits every Haskell file under a package path, so a file a test reads as
  text gets the imports too: pandoc's org reader tests include
  `test/command/6466-*.hs` and `3510-src.hs` by line range, and failed from
  2026-11-30 until those were restored (2026-12-16). The audit that day
  compared the files the pass edited with the `.hi` files of the dist's
  build trees and with the module paths the cabal files allow: of the 370
  edited files no component compiles, all but pandoc's five are examples,
  benchmarks, tools and dead code, which need the imports if they are ever
  built.
- Strip only the manifest package paths plus `projects/*/vendored/*`, as
  `add.rb` does. `Strip.tree` over the whole directory rewrites unbuilt
  sibling packages and parser fixtures. After a strip, grep the bare name
  again: a non-breaking space or an odd layout can defeat the pragma regex.
- A deliberate deviation from upstream is an edit committed with the removal
  and noted, with its reason, in the manifest's `patched` field. The
  pristine sources are in the absorption commit of 2026-11-30, so `git diff`
  against it shows the fork's whole deviation. A same-version copy under
  `projects/*/vendored/` needs the same edit.
- `haskell-src-meta` maps template-haskell's `Extension` constructors in
  both directions and `persistent` lists required extensions by constructor:
  both need an edit with every removal. Find such code uses with a grep for
  the bare constructor name over the corpus sources.
- Implicit users of an extension are found only by building: a package under
  Haskell98 or Haskell2010 can rely on it without naming it. Expect two or
  three build rounds per tier when editing, since cabal stops at the first
  failing module per component.
- Never run cabal by hand inside a `dist/` directory, and never add a
  package the compiler's global database already provides at the same
  version.
- Hadrian builds cabal-install into `stage1/bin/cabal`, and the corpus
  runs that cabal. Its libraries (HTTP, async, hashable, network, random,
  unordered-containers, zlib and the rest of `cabalInstallPackages`) are
  registered in their own database, `stage1/lib/cabal-install.conf.d`,
  not in the global one: every compilation reads the global database (the
  closure there cost about 2 MB of allocation each, 19 testsuite metrics),
  and cabal's solver prefers an installed package (Note [The
  cabal-install package database] in `hadrian/src/Context.hs`). The
  corpus uses them as installed packages: `check.rb` and `add.rb` pass
  `--package-db` to cabal, `typecheck.rb` passes it to ghc, and the
  database's cache is part of the dist digest. Hadrian's Shake database
  from before the split asks for the old entries and races two
  registrations of one library: an older build root needs its
  `hadrian/.shake.database` moved aside once (a full rebuild).
- Two standalone projects test in-tree code with the corpus driver:
  `libtests` (tier 1; the libraries' and utilities' cabal test suites and
  benchmarks, through wrapper packages `<lib>-tests` that
  `external-packages/intree.rb` writes from each library's cabal file) and
  `cabal` (tier 2; the Cabal repository's packages, cabal-testsuite run
  through the manifest's `test_exec`). Rerun `intree.rb` after editing a
  library's cabal file. `add.rb --freeze` solves with a compiler wrapper
  that reports the removed extensions as supported, since Hackage's metadata
  is unstripped; the vendored copies are stripped before they build.

## Unused imports

An unused import is an error with no flag (`DELETED-WARNINGS.md`). After an
edit that can leave imports behind (a strip, an import rewriting, a removal
that drops uses), find the sites by building and trim them with
`prelude-imports/unused.rb` (`parse` a log, `trim` the sites; its README
has the modes and the pitfalls: files compiled under several
configurations, packages sharing a relative path, a record field used only
inside a Template Haskell quotation, which GHC does not count). Never
re-run a trim with sites from an earlier state of a file: the tool refuses
a site whose quoted source line has moved, and one the log did not quote
unless the reported line is the import itself, but a repeat still wastes
a round. Trim the testsuite with `--home-empty`, which keeps a test's own
module imported as `import M ()`: the import carries the module graph the
test may be about. `unused-testsuite.rb` maps a testsuite log's failures to
sites and lists the generated or copied files for hand edits;
`unused-testsuite-accept.rb` lists the tests whose diff is only import
diagnostics or shifted positions. For the corpus, the measurement wrapper
under `baselines/` logs each compilation by its working directory, the
exact attribution. GHC credits a name to one import (`bestImport` in
`GHC.Types.Name.Reader`): unqualified over qualified, a whole import
over an item list, a `T(..)` item over a listed name, then the earlier
position. So `import Data.Int (Int)` beside a whole `import Prelude` is
always redundant; a test about two import forms puts each on its own
module with a use, and one that cannot goes, since the error silences
the warning it showed.

Every module imports the Prelude whole since 2026-12-31
(`prelude-imports/README.md`, "The whole Prelude"): new code does not list a
name that the Prelude exports, and hides one that clashes. Only an alex or
happy grammar lists them, exactly those its generated module uses
(`prelude-imports/grammars.rb`). A type variable
named like a Prelude function (`id`, `mod`) then gives GHC-54201, a warning
in `-Wall`, cured by hiding the name. A typecheck of the corpus does not see
a `Setup.hs`, an `.hsc` file or a module under a macro that `typecheck.rb`
does not define; `check.rb --all --no-tests` does. weeder's `.stdout` and
`.failing` files hold line numbers of their fixtures.

A dodgy import is an error with no flag too (`DELETED-WARNINGS.md`): a
`hiding` clause naming something the module does not export (the old
`import Prelude hiding (catch)`), a child the hidden type lacks, or a
`T(..)` item for a `T` with no constructors, fields or methods to bring
along (a synonym, an abstract type). Found by building, or beforehand
from export lists: the interface dumps of the built libraries and the
corpus dist, as `dodgy-corpus.rb` did on 2026-11-30 (a scratch tool,
gone with its `baselines/` directory; `external-packages/export-scan.rb`
is the export-side successor).

A dodgy export and a duplicate export are errors with no flag as well
(`DELETED-WARNINGS.md`): a `T(..)` item whose `T` has no child in scope (a
synonym, a type or data family, a class without methods, a type imported
abstractly), a `module M` item that exports nothing (`import qualified M`,
`import M ()`, a module of named defaults alone; a Backpack signature's is
exempt, being a requirement the merge fills: `signature A(module A, T)`,
bkp54's `module N` of a qualified import), a `type ..` or `data ..` wildcard
matching nothing; and an entity named in two export items explicitly or
alone beside an item that covers it (`f, f`; `T(..), T(A)`; `C(m), m`;
`module M, f`), a `module M` twice, a wildcard twice, a named default twice.
Two `module` items, `T(..)` beside `module M`, and a class beside its
associated type (`C(..), T(..)`) still pass (`dupExport_ok` in
GHC.Tc.Gen.Export): a fixture that needs the same name exported twice with
and without a warning re-exports it through a `module` item
(ExportWarnings_base's `module Unwarned`, an import alias; ExportWarnings6's
`module` of itself; base's GHC.Num exports Integer and Natural through
`module Undeprecated`, an alias of two imports, beside the deprecated
`Integer(IN, IP, IS)` and `Natural(NS, NB)`). Hadrian compiles every stage-1
module with `-Wall`, so a plain build log with neither warning is the record
for the tree once no pragma names a flag (GHC.Num's `-Wno-duplicate-exports`
hid its two sites); in the corpus a package without `-W` hides a dodgy
export and a pragma or `-w` hides either, so three tools measure before the
flags go: `build-warnings/sweep.rb` typechecks every source of the test
roots with the flags forced (one file at a time, so a third of the files do
not typecheck and hide their sites; the run finds the rest, and haddock's
own fixtures under `utils/haddock/*-test/src` are outside the roots),
`external-packages/export-scan.rb` checks the corpus's `T(..)` and
`module M` items against the dist's interface files, and
`external-packages/typecheck.rb` typechecks a built package against the
dist's package database with the flags forced (base-compat's 83 names listed
beside `module Base`, extra's 12). A name a `module` re-export already
covers is deleted from the list, resolved for the base the corpus pins, not
guarded.

An uninitialised record field is an error with no flag as well
(`DELETED-WARNINGS.md`): a construction `C { f = e }` that leaves a lazy
field out, a `C {..}` under RecordWildCards with a field not in scope, or `C
{}` of a constructor with fields stops the module, under `-w` too (a missing
strict field was always an error, GHC-95909), so the desugarer's
`recConError` thunk and the `RecConError` exception are never built (the
code stays). The field is written out: its real value, or `error "..."`,
what the thunk was, for a field the program never forces (a `QuasiQuoter`
with only `quoteExp`, the common corpus shape; under OverloadedStrings the
new literal needs `fromString` in scope, and under CPP the import goes in
the branch that uses it). `build-warnings/sweep.rb --flag missing-fields
--code 20125` found 19 of the testsuite's 23 sites in 16 files (its
pragma-drop pattern now stops at `#` too, for a `flag#-}`); the testsuite
run found the rest, in a quoter module that parses only under its test's
`-XTemplateHaskell` and in pragma001/002, whose `-w` canary is now a missing
method; WerrorFail2's `-Werror=` point moved to missing-signatures beside
`-Wall`. The flag was in `-Wdefault`, so the corpus's last-run logs show
every site of a package without a pragma or `-w` (3 in 2 packages), and
`external-packages/typecheck.rb` the rest after the strip: it now takes
`PKG:lib:NAME`, `PKG:test:NAME` or `PKG:exe:NAME`, typechecks a module whose
pragma says `-w` through a copy without it, evaluates `os`, `arch` and
`impl(ghc ..)` conditions (a cabal flag's is taken as true: shakespeare's
TEST_COFFEE quoter), passes `-fkeep-going` and puts the plan's build tools
on the PATH. A test of the missing field's bottom (hspec-core's
`RecConError` location, ChasingBottoms' `isBottom (A2 {})`) cannot be
written here; the corpus's are in test suites it does not build and keep
their sites, as does ghc-hs-meta's fake Settings, a dependency never built.

An instance that leaves out a method of its class's minimal complete
definition, or an associated type with no default, is an error with no flag
as well (`DELETED-WARNINGS.md`): GHC-06201 and GHC-08585, under `-w` too,
for an anyclass-derived or a spliced instance as for a written one. Exempt
are an instance whose context has an `Unsatisfiable` or a `TypeError`
constraint, since neither can be used (`unusableCtxtPred` in
GHC.Tc.TyCl.Instance and the Bool `tcATDefault` takes; the fork extends
GHC's Unsatisfiable rule to TypeError and to the associated-type check, for
servant's catch-all instances), and an instance in an hs-boot file or a
signature. The method is written out as `error "..."`, what the thunk was: a
class declared in the same file gets it as a default, an imported class's
instance gets the binding, and a binder must be visible, so the method joins
the import item that names the class (`Eq((==))`; GHC-54721 otherwise)
unless another import lists it, since a name listed twice is a redundant
import. `tools/fill-mm.rb` did that from the sweep's outputs (232
sites in 115 files of the test roots) and from a direct typecheck of the
corpus modules the strip touched (17 in 6 files; `typecheck.rb` needs the
plan, which a `check.rb --only` run leaves covering that package alone). The
testsuite run found nine more: five under a `-w` or `-Wnot` pragma, which
overrides the sweep's forced flag (its mirror drops those two now), two in
files that do not typecheck alone (T5462Yes2, T8848) and two haddock html
fixtures, which are outside the roots (Bug294, HiddenInstances; a quoter the
sweep cannot parse without its test's flags is the same case). A test whose
point was the diagnostic is compile_fail (WarnMinimal, tc254, T14094,
T9968a, bkp47); the error stops the method typecheck and the deriving pass,
so a later type error or a derived instance's own errors leave the
expectation (T13784, ghci050; T14094 keeps only its derived instance); the
runtime `NoMethodError` is reachable only through a `MINIMAL` pragma that
does not name a method without a default, which is how exceptionsrun001
still raises it (the class gets the flagless GHC-13511 warning, which a run
test does not compare); pragma001's canary is an unrecognised pragma now.

An unused local binding is an error with no flag as well: a let- or
where-bound function or variable, or a variable of a local pattern
binding, that nothing uses stops the module, under `-w` too. A name
beginning with an underscore is never reported, which is how a binding a
test exists to show is kept. The renamer reports it, so a module with one
shows none of its typechecker diagnostics. The GHCi prompt counts a
statement's binders as used (`tcUserStmt`). happy writes
`{-# OPTIONS_GHC -w #-}` into every parser, which hides nothing now:
`dropUnusedTemplateImports` puts the template's debug-only
`happy_list_to_list` under its `HAPPY_DEBUG` conditional, and the corpus
happy-lib templates carry the same guard; a grammar's own unused
bindings are found by typechecking the regenerated parser with
`-Wunused-local-binds` forced on a still-flagged compiler (the cheap
check above, after the nix happy and the same fix-ups).

Use is transitive from the body (`findUses` in `rnLocalValBindsAndThen`): a
binding nothing uses marks nothing used, so `x = f y` leaves a let-bound `y`
reported, and `!_ = e` or `_ = e` keeps none of the names in `e` alive,
nor does `_x = e` or `!_x = e` since 2026-12-23: an underscore keeps a
name from being reported but no longer makes its group used (`findUses`
in GHC.Types.Name.Set; GHC's rule, measured 2026-12-21, kept `y` alive
through `_x = f y`), and the error then names the unused `_x` that
mentions the reported name; a bang-let kept for its effect goes into the
body (``e `seq` ...``). A
compile_fail test whose subject is a dead binding loses its typechecker
error to the renamer: underscore the binding and accept the shifted
positions. A deleted dead binding may have fixed a type (T3207) or carried
an import item's last use, and a multi-module program reports only its first
failing module, so typecheck every edited program whole, under its all.T
flags, before the run. The measurement of the testsuite with the flags in
EXTRA_HC_OPTS under-counted this flag by half (66 tests of 109): the build
and the testsuite run are the count.

An unused pattern variable is an error with no flag as well
(`DELETED-WARNINGS.md`): a variable bound by a term-level pattern (a
function equation, a lambda, a case alternative, a `do` bind, a view or
bang pattern, an invisible type pattern `@a`) that the right-hand side
does not use stops the module, under `-w` too. A name beginning with an
underscore is never reported; a bind statement at the GHCi prompt, a
pattern quote and the fields a `{..}` wildcard binds are exempt, and so
is derived code, through the `tcl_in_derived_code` bit of the local
environment (the inaccessible-code bit, generalised: `renameDeriv` sets
it as `tcMethods` does for a derived instance), since a derived `fmap`
binds `f` in every equation and uses it only where the constructor
mentions the last type variable. The renamer reports it, so a module
with one shows none of its typechecker diagnostics, and a `[d| |]`
quote's binders are reported at the quote, spliced code's at the splice
(a generator writes `wildP`, or `mkName "_x"`). The fix is a wildcard,
or `_name` where the name documents or a test's expectation names it;
`x@p` loses its `x@`, a pun `C { x }` becomes `C { x = _ }`, and an
operator binder (`f (+) x`) is used or renamed, since it cannot take an
underscore. `tools/rewrite-um.rb` does the first four from a site
list (`path<TAB>line<TAB>col[<TAB>name]`), right to left within a line,
and verifies the name: the code is GHC-40910 for the top-level, imported
and type-pattern provenances too, so a site list without names put 70 of
those under the rewriter, and an as-pattern is `x@p` with nothing
between, since `t1 @t2` is two invisible binders and `a @ b` an infix
definition (both mangled before the rule was tightened). happy names
every binder it generates: in coerce mode every stack slot, `happyRest`
and `tk` of a monadic reduction, the error handler's three arguments,
`happyReturn1`'s token list, the `$$` payload of the token dispatch, the
token of the end-of-input action and report of a grammar without
`%lexer`, and the template's `happyAccept`, `happyShift`, `happyDropStk`,
`happyTcHack` and `happyDontSeq` arguments; `wildcardUnusedBinders` in
`hadrian/src/Rules/Generate.hs` reads each reduction and lambda whole and
wildcards what the body never mentions (the template lines are in
`dropUnusedTemplateImports`'s table), the corpus happy-lib copies
generate the shapes themselves (`ProduceCode.lhs`, `HappyTemplate.hs`;
the purescript copy's older template ignores more) and their checked-in
frontend parsers carry the template edit. alex's wrappers bind nothing
unused. Measured with `build-warnings/sweep.rb --flag unused-matches
--code 40910` (9,641 sites in the test roots; the old happy outputs of
nofib/gc/happy, HappyTest, T20261, T5631 and joao-circular carry LINE
pragmas into a template, so their sites come from copies with the
pragmas blanked), `tools/scan-corpus-um.rb` over every corpus
component (3,065, a third in parsers generated at build time) and the
generated parsers of the compiler and hpc typechecked through copies
with their `-w` dropped (667, all but five the generator's); haddock's
fixtures are outside the sweep roots and were typechecked in a loop.

The build and the testsuite run then found what the measurement could
not. Cmm/Parser.y's five hand-written sites (three `other` catch-alls, the
`op` of an empty-list equation, an unused `platform` bind), since only
Parser.y's hand-written code had been checked; and `wildcardUnusedBinders`
runs in the happy rule, so the generated parser of a grammar that did not
change (Cmm/Parser.hs, hpc's) must be deleted for the pass to apply, as
for any fix-up table. In the test roots, 131 sites in 84 files outside the
sweep's reach: GHCi scripts (a `let` at the prompt reports its pattern
variables, only a bind statement is exempt), the plugin packages a
Makefile `pre_cmd` builds (cabal stops at the first failing module, so a
loop over every plugin source with `-fno-code -package ghc` found the rest
at once), ghc-api programs, the tcplugins, nofib's awards, haddock-test's
own sources, a `.hs_1` template a Makefile copies, a
`-fdiagnostics-as-json` test. Shapes that need more than a wildcard: a
linear binder that an empty case or a hole leaves unused takes `_x`, since
a wildcard is a non-linear pattern (LinearEmptyCase, LinearHole); a binder
whose name is the point stays and is used through `const` or its own
body, since an underscore name is never reported as shadowing (T1972), is
not a hole-fit candidate by that name (T14273) and is not what a quote's
`mkName "x"` captures (T5037); an invisible binder whose pun error is the
typechecker's, which the renamer's error would pre-empt, gets a use in a
pattern signature, `f2 @b (_ :: b)` (T23738_fail_pun); a conflict or
shadowing test keeps its duplicated binder and accepts the unused errors
beside its own (T14114, T22478b, T22478d, TyAppPat_Nonlinear*, qq006,
TH_spliceD1); exactprint's `.expected.hs` files are parsed, never renamed,
and the sweep's rewrite of them is reverted. The layout trap: a site on
the line that opens a `do`, `let`, `where` or `of` block with the block's
first item after it moves the block's column by the change in length
(`xs` to `_`, `x` to `_x`, `x@` dropped), and the continuation lines at
the old column then parse as something else (stm046, stm048, T14066;
web-routes in the corpus); `tools/layout-shift-um.rb` finds such
lines in the diff against HEAD and moves the block. 113 tests accepted
cosmetic diffs (`_x` in a message, a shifted column, a source listing),
and the hypsrc refs of the two haddock fixtures edited.
The tier runs then found what `typecheck.rb` cannot typecheck (QuickCheck's
Random.hs under its CPP, in all four copies: the sites of a module behind
the first failing one show only in the next round, so a copy's remaining
modules are fixed by text in every copy at once), a grammar's hand-written
`happyError` (pretty-show), a layout slip of my own in the happy-lib
generator edit (a `case` alternative one column short), bytestring's
tests, which only libtests builds (`otherwise -> Nothing` as a case
alternative binds a variable named `otherwise`), and hamlet templates:
hamlet's `$maybe`, `$forall`, `$with` and `$of` bind pattern variables
through the quasiquote, reported at the quote one template per round
(each failed splice stops the module), and its `{..}` expands to a pun of
every field, which the RecordWildCards exemption does not cover; an
underscore name is a valid hamlet variable, so the binder a template
never uses within its own block takes one, and a scan of every template
body (inline and `.hamlet`) for a binder its block never mentions found
them all at once.
Tier 2 added test suites the scan never built (attoparsec, clock, encoding,
persistent; a proxy argument that pins an instance type, `(s :: a)`, keeps
its scope as `(_s :: a)`), uniplate's builder helpers, QuickCheck 2.14's
own shapes, and a generator: persistent's TH binds the argument of
`tabulateEntityA` and `tabulateEntityApply` for a sum entity whose body is
an error, so the clause takes `WildP` there, as the splice is reported at
every `share` of a sum entity.

An unused binder of an explicit `forall` is an error with no flag as well
(`DELETED-WARNINGS.md`): a type variable a user-written `forall` binds
that the rest of the type never mentions, in a type signature, a nested
`forall`, a data constructor's existential `forall`, a standalone kind
signature, a data declaration's kind, a rule's or a SPECIALISE pragma's
type binders or a quoted type, stops the module (GHC-54180,
`TcRnUnusedQuantifiedTypeVar`), under `-w` too; the binders of a
declaration head (`data T a`) stay exempt, since dropping one changes the
kind. A visible binder (`forall a ->`) is reported too, and a type
variable has no underscore form, since a wildcard binder is rejected in a
forall telescope. The fix is to delete the binder
(`tools/rewrite-uf.rb` from a site list
`path<TAB>line<TAB>col<TAB>name`; a telescope left empty goes with its
dot, a visible one is listed for a hand edit), or to use it: in a kind,
`forall (a :: k) -> t` becomes
`k -> t`, which is not the same kind (`Bool -> Type` does not match
`forall (b :: Bool) -> Const Type b`, so T22762's `G` uses its binder
instead), and a term's required argument gets a `Proxy a` argument or
result, since that quantifier has no arrow form (the ghc-api test
T25121_status takes the argument's and the result's kind of its
constructor arguments through two type families, `ArgK` and `ResK`). A
binder whose only use was a visible type application at the call sites
(`f :: forall a. Int`, `f @Bool`), a scoped use in the body
(`(mempty :: m)`), a constructor's phantom existential applied at
construction (`FromType @f`) or a standalone kind signature's invisible
binder that a `@a` in the declaration head picks up (`type F :: forall a
(b :: a -> Type). a -> Type; type F @_ @f x = f x`) counts as unused:
such a parameter is declared in the head instead. Measured with
`build-warnings/sweep.rb --flag unused-foralls --code 54180` (166 sites in
111 files of the test roots; the compiler, the libraries and the
utilities are compiled with `-Wall`, so the build log is their record,
zero beside the one pragma in GHC.Internal.Records), `typecheck.rb` over
every corpus component (6 sites in 3 packages) and haddock's fixtures in a
loop (one). Tests whose point was the shape are compile_fail with the
error (T5331, the flag's test; the kind-signature tests T16723, T16724,
saks030, T23514c, T17705, T15788, T15807a, T15817, T15874, T15942, T22383,
T23918, T26020, T26020a, T16152); a test whose own error is the renamer's
keeps its binder and accepts the unused errors beside it (T17594b's six,
T18021, T16110_Fail1, ExplicitForAllFams4a and 4b, T23734, T23778,
T22560_fail_c, T22326_fail_nonlinear, T16635c); a should_fail test whose
error arose from the vacuous forall itself keeps it and shows the new
error instead (T15825, T15795a, T15807, T14618, T17077, T18640a); and a
typechecker-error test whose binder was incidental gets a use or loses
the binder, since the renamer's error would pre-empt its own.

The build and the testsuite run then found what the sweep could not:
three GHCi scripts (T24459's `:info` test of invisible binders, 29 SAKS
sites; T18522-ppr; saks023) and a makefile_test (T27629), since the
sweep sees neither a `.script` nor a Makefile-driven test, and four
shapes a `Proxy` rewrite has to respect: a linear argument cannot be a
wildcard, which is a non-linear pattern (LinearNoModifiers binds and
consumes it); a data declaration's kind signature must end in `Type`
syntactically, so a type family application there (`Const Type b`) is
rejected and T22762 is compile_fail with its original signature; a
deleted binder may have been a scoped type variable of a kind signature
in the body (T15588), and a longer equation head shifts a `let` block
(`layout-shift-um.rb`); a plugin that matches the binders of a Core
right-hand side (T27629's `/\x. \t. [t]`, injecting `mkD @x`) keeps its
phantom type variable through a `Proxy x` argument placed after the
term argument the plugin takes first.

The tier runs then found basement's second `index` (Sized/UVect, the
shape of Sized/Block's), which `typecheck.rb` had not reported for a
component it said it typechecked whole, so a site the scan reports in
one module is grepped for in its siblings before the run, and weeder's
golden output, which carries the line of a fixture declaration that a
stripped pragma moved.

An unused top-level definition is an error with no flag as well
(`DELETED-WARNINGS.md`, 2026-12-13): a top-level name that is neither
exported nor used, a function or variable, a type constructor or class, a
data constructor, a record field or a class method, stops the module, under
`-w` too (GHC-40910 with the `UnusedNameTopDecl` provenance; the
`-Wunused-binds` group went with its last member). A name beginning with an
underscore is never reported, a module without an export list exports
everything and is never affected, a headerless module is `Main (main)`, and
in an hs-boot file only a definition without a parent is reported. Use is
transitive from the roots (`findUses` from the exports in `tcg_dus`, plus
`tcg_keep`): the exports, the bodies of instance declarations, rules and
annotations. Measured with the built compiler: an instance that *defines* a
method does not use it, a deriving clause keeps exactly the constructors
its generated code names (a derived `Show` names every one, a derived `Eq`
compares nullary constructors by tag and names none of them; measured
2026-12-21, the record had said deriving keeps none), an associated type
instance does use its family, and a use inside an unused binding counts for
nothing, so `g = f` keeps `f` dead, and so does `_x = f` unless something
references `_x` (since 2026-12-23; GHC counted an underscored group as
used, which a measurement found in three corpus places: hspec-core's
`_ignoreUnusedWarning`, the `_Ctor` prisms lens's `makePrisms` generates,
with no exemption for spliced names, and hashable's instance checks, which
now mention only imported names). A
spliced declaration is reported at its splice (brick's `suffixLenses`); a
generated parser or lexer defines template bindings the grammar never uses,
which `dropUnusedTemplateBindings` in `hadrian/src/Rules/Generate.hs`
deletes per generated file (the names the build reported; `happyInTok`
applies the `HappyAbsSyn` newtype constructor, which happy's note wants
kept, instead of a synonym) and the corpus alex and happy leave out
(since 2026-12-22; the corpus wrapper had deleted them on the error's
report); alex's injected `-fno-warn-unused-binds`
pragma line goes the same way as its imports line. The check runs after the
typechecker and masks nothing, so the measurement is a warning pass with the
still-flagged compiler:
`build-warnings/sweep.rb --flag unused-top-binds --code 40910` (3,484 sites
in 387 files of the test roots, 1,000 of them two renamer timing tests and
1,256 the hartel programs), the testsuite with
`EXTRA_HC_OPTS=-Werror=unused-top-binds` (which Hadrian's RunTest reads; a
`-w` in a test's flags hides the run's sites, nofib's, and the diffs show
the error without the `error:` word), a corpus build through a wrapper root
appending `-Wwarn -Wunused-top-binds` with tests
(`tools/make-wrap-root-utb.rb`, `utb-sites.rb`: 685 sites in 91 files) and
`tools/scan-corpus-utb.rb` for the modules a pragma or `-w` hid, then the
edited tree verified under the same harness to zero before the compiler
changed. The fix by shape: a dead definition is deleted, with the imports
only it used, whether or not its module has an export list; a field nothing
reads takes an underscore, and an abstract type is never opened for it; an
export is the fix only where the author plainly forgot (a `@since` on the
name, exported siblings, a module meant for GHCi), since it silences the
error, keeps the dead code and widens the interface; and a dead name of a
test module may be a test its author forgot to run, so it is run where it
passes. (The rewrite of 2026-12-13 put every dead name on its module's
export list, in 67 corpus modules; corrected 2026-12-28 with
`tools/delete-defs.rb`.) In the test roots, a `(main)` list with many dead
names goes, a headerless run test loses the dead declaration group, a
headerless test with an expected stderr underscores it, and a fixture whose
point is an unexported name uses it from an instance body (the module-system
tests, T25901's helpers; an underscored binding would do as well, a deriving
clause only for a constructor its generated code names); `rewrite-utb.rb`
(not kept) did the mechanical shapes, blind to a header inside a block
comment (dsrun006, nucleic2), to an `#include`d prelude reported through its
includers (hartel's Fast2haskell.hs must not be edited) and to a closing
line after a CPP branch whose last item ends in a comma, where its leading
comma makes two (rere's LaTeX.hs, a parse error hidden behind blocked rows
until 2026-12-13). Tests whose point was the warning are compile_fail.

The build and the testsuite run then found what the measurement could not: a
ghci script uses the unexported top-level names of the module it loads, so a
headerless file a `.script` loads keeps its definitions under `module Main
where` (ghcirun002, T13087), and a name a script expects out of scope stays
unexported and named, kept alive by an `{-# ANN g () #-}` pragma, which the
renamer counts as a use (Safe Haskell rejects ANN: an underscore there, and
the message accepted); a data constructor cannot take an underscore, so
T5631 exports its type (`HappyAbsSyn(..)`) and underscores its other 205
names; a dead definition's INLINE pragma, the `where` block it alone owned
and the imports it alone used surface only in the run; a Core or IPE dump
test changes when a dead binding is exported rather than deleted (T12603,
T21717, T23907: delete); haddock's html fixtures are outside the sweep roots
(typechecked in a loop: twelve files whose hidden constructors, fields and
methods are what they document, kept with ANN pragmas, which haddock does
not render, so no ref changed); and `--only=` with a name that is not a test
(Test4, a helper module) aborts the whole run. The fresh-dist tier runs then
found a type-level operator in an export list (`type (<&>)`), a benchmark
stanza whose only use of a package was dead, which the unused-packages check
then reports, and the corpus wrapper's generated-file test keyed on
`alex_tab_size`, which its own first heal deleted (then `alex_base`; the
wrapper, which healed generated lexers and parsers, is gone since
2026-12-22, the corpus alex and happy writing modules this compiler
accepts); and alex's own test suite, which compiles its lexers with
`-Wall -Werror` once alex builds, and had one grammar with dead user
code (default_typeclass.x exports everything). An import the fork's
import pass listed in a grammar's header for a template binding was
unused once that binding went, and is reported at the grammar through
its LINE pragma (language-javascript's `Data.Tuple (uncurry)` and
`Data.Function ((.))` for `utf8Encode`), GHC quoting the generated
file's physical line under the grammar's line number: the grammar's
header is where it is fixed. `check.rb --only` takes
roots only and silently ignores a dependency's name: verify a dependency
through a root that needs it (hjsmin for language-javascript). A test
whose fixture is dead code by design (weeder's
`weed`) underscores it and its golden output. check.rb's row for a
project root says ok while a package inside the project fails to build
(purescript's happy-lib 2.0.2, whose pruned parsers kept the `let` block
of a deleted `happyMonad2Reduce` after the template's blank line): read
the project's own `build finished` line.

A record wildcard that binds no variable, or none that the right-hand side
uses, is an error with no flag as well (`DELETED-WARNINGS.md`,
2026-12-13): the `..` of a record pattern (a function equation, a lambda,
a case alternative, a `let` or `where` binding) that binds nothing, since
the pattern names every field or the constructor has none, is GHC-15932,
and one none of whose bound variables is used is GHC-83475, under `-w`
too; a nullary record wildcard (GHC proposal 496, `f T{..}` for `data T =
T`) is always the former, and a construction `C{..}` is never checked but
uses the pattern's binders. The renamer reports both, so a module with
one shows none of its typechecker diagnostics, and a GHCi `let C{..} = e`
counts its binders as used, as every prompt statement does. The fix is to
omit the `..` (`C{}` for a constructor without fields) or to use a binder;
a test of the wildcard binders' exemption from the unused-match check
keeps one binder used and another unused (T4404). Measured with
`build-warnings/sweep.rb` (43 sites in 17 files of the test roots; 89 of
the 90 files with a wildcard typechecked, the last uses its binders) and
`tools/scan-corpus-rw.rb` over every corpus component (3 sites,
shake's), and the five GHCi scripts with a wildcard were run by hand.

A `do` statement that discards a value is an error with no flag as well
(`DELETED-WARNINGS.md`, 2026-12-13): a body statement other than the last of
a `do` block, or at the GHCi prompt, whose type is not `m ()` stops the
module, under `-w` too, as GHC-81995, or as GHC-08838 when the discarded
value is an action of the block's own monad (`do { return (return 3); blah
}`, the former `-Wwrong-do-bind`, checked first now that both are always on,
and only for a monad that is not a newtype, since the type is normalised
first: a nested `IO` action is the general code); a result of type `()`,
`Any` or `UnusedType` passes, and the check sees only the standard `>>` the
expansion of a `do` block applies. The fix depends on the statement's shape,
never `_ <- e` alone: a `mapM`, `forM`, `sequence`, `replicateM` or parsec
`many` whose application is the whole statement (also under `liftIO $`)
takes its underscore form (`mapM_`, `skipMany`), the item joining the import
that lists the plain name, which goes when nothing else uses it; a statement
whose discarded type is a type variable only because the enclosing function
has no signature gets the signature (shake's 24 test drivers `test build`,
whose `testBuild` fixes `build :: [String] -> IO ()`; conc066's `loop`,
hTell001's helpers, rebindable2's `test_do`, whose `f;` is the test's use of
`>>`); otherwise `void e` (`void (e)` on one line, `void $ e` for a `$`
chain or a multi-line statement) where the file at HEAD, else its package,
already uses `void`, with `void` joining an import of Control.Monad or
Data.Functor the module has, and `_ <- e` where the file or package writes
discards that way or `void` is out of reach. `tools/revisit-db.rb`
does that from the diff against HEAD (`inventory` classifies and decides,
`apply` rewrites, `unmap` undoes a rename), `sig-db.rb` the signatures and
`fix-imports-db.rb` the import consequences from a typecheck round: a bind
statement needs `>>=` in scope and a body statement `>>`, each error visible
only once the other is fixed, so the rounds cascade; a rename must cover the
whole statement (`many p >> string s` discards the chain's result, not
`many`'s), a name the file defines itself is not the library's (ShellCheck's
where-bound `for`), an import inside a CPP branch is not in scope (shake's
FileLock), and a re-exporting module may leave a name out (pandoc's Org
parsing module has `skipMany1` but not `skipMany`). Measured with
`build-warnings/sweep.rb --flag unused-do-bind --flag wrong-do-bind --code
81995 --code 08838` (331 sites in 176 files of the test roots) and
`tools/scan-corpus-db.rb` (1,562 sites in 186 files of 47 components;
a `-Wno-` pragma file is reported through the tool's mirror copy, whose path
the resolver must map back, and `typecheck.rb` prints each error's first
line only, so its "not in scope" names nothing), haddock's three packages,
which carried `-Wno-unused-do-bind`, typechecked by hand (none), and the 21
GHCi scripts with a `do` block run by hand (none).

The build and the testsuite run then found what the sweep could not: the Cmm
parser's hand-written `cmmIfThenElse` (Cmm/Parser.y), whose `then_part` and
`else_part` were type variables for want of a signature, since a generated
parser's `-w` hid the warning from the baseline and only the compiler's
`-Wall` modules had been measured (a grammar's hand-written code is
typechecked with the flag forced before a removal, as for
unused-local-binds); and 37 sites in 21 files outside the sweep's reach:
ghc-api programs that need `-package ghc` (`load LoadAllTargets`,
`execStmt`, `runDecls`, a plugin loader), `.hsc` files (IOManager, T23697),
programs a Makefile `pre_cmd` builds (ffi023, hs_try_putmvar002 and 003),
rts and linker tests, nofib's k-nucleotide and the Eval monad's `rpar` and
`rseq` in EvalTest, which took `_ <- e` through the same tools, `void` where
the file already used it and `mapM_` for ffi023's inner `mapM`, with the
imports repaired from a typecheck of each file (`-package ghc`, hsc2hs first
for a `.hsc`). hTell001 reads its own source, so any edit moves the
positions its stdout prints (accepted), and T19926's stderr gained the
trustworthy-safe warning of the previous commit, whose compiler had not been
built before this round (accepted). The tier runs then found what
`typecheck.rb` cannot typecheck: QuickCheck's Test.hs under its CPP (the
`tryEvaluateIO` of a failed callback, in all four copies, each after its own
version's style) entropy's nix-only EntropyNix.hs (an `evaluate` for
effect), the megaparsec sites of hledger's Hledger.Cli.Version and
Hledger.Cli.Commands (a component the scan could not typecheck at all:
`typecheck.rb` trips on Version.hs's `.` before any site; one module per
round, since cabal stops at the first failing module, so `check.rb --tier 2
--only hledger` is the loop) and then hledger-ui's ErrorScreen behind it
(eight megaparsec sites in two rounds, `void`, its package's style), and the
test suite of tls (HandshakeSpec's `takeMVar` and `join $ takeMVar`), fixed
by text with the same tools, one package per round since a failing
dependency blocks the rest; and indexed-profunctors's configure-step race.

The `pattern` namespace specifier of import and export lists is gone
(2026-12-14, `DELETED-WARNINGS.md`): `import M (pattern P)` and `module M
(pattern P)` are parse errors, `data P` is the form (ExplicitNamespaces is
hard-coded on), and `-Wpattern-namespace-specifier`, GHC 9.14's deprecation
warning for the specifier, went with the syntax, leaving `-Wcompat` empty;
the AST constructor `IEPattern` is gone with every case on it. The bootstrap
compiler was GHC 9.12, which has no `data` in those lists, and the stage-0
sources (the compiler, Cabal, os-string, semaphore-compat, time, unix,
haddock-api) hold 230 such items, so the bootstrap moved to GHC 9.14.1 with
the removal: ghc.nix's own nixpkgs (nixos-25.11) stops at 9.12.2, so
`flake.nix` pins nixpkgs to nixos-26.05, makes ghc.nix follow it and sets
`bootghc`; a new bootstrap means `./boot && configure_ghc` again, since
`hadrian/cfg/system.config` records the old compiler's path, and a full
rebuild. Before deleting syntax, check what the bootstrap accepts in the
`stage0Packages` set of `hadrian/src/Settings/Default.hs`, which both
compilers compile. Every source says `data`, the cabal-install and
cabal-testsuite sources under `libraries/Cabal`, which the corpus's cabal
project compiles through symlinks, included. `rewrite-pns.rb scan` finds the
sites by text (the module's export list and each import declaration's item
list, comments, strings and `#` lines masked; a site inside a subordinate
list is listed for a hand edit, being a parse error already), which the
sweep and `tools/scan-corpus-pns.rb` (typecheck.rb with the flag
forced) confirmed site for site; the sweep passes a makefile_test's target
name as a flag, so it never parses those files (Ppr017, Test13163,
PprExportWarn, Ppr021), and only the text scan sees them.
`tools/manifest-pns.rb` writes the manifest notes. Haddock's LaTeX
backend prints a module's export list from the exported entities, a pattern
synonym as `pattern X` whatever keyword the source used, so no reference
changes (a prediction to the contrary failed haddockLatexTest); the HTML
backend renders declarations only.

A tab character in code is an error with no flag as well (2026-12-14,
`DELETED-WARNINGS.md`): the lexer reports the first tab of a module and
counts the rest (GHC-94817, the former `-Wtabs`, which was on by default); a
tab inside a comment, a string or a character literal (a string gap and a
multiline literal included) is not code and stays. The fix is
`tools/detab.rb` (`scan` lists, `fix` expands): a tab in layout was
read as advancing to the next multiple of eight columns (`advanceSrcLoc`),
so spaces up to that column change neither the layout nor any reported
column, and the tool masks comments, strings and `#` lines and takes the
bird-track lines and the `\begin{code}` blocks of a literate source as code
(the blocks were added after the first run: five nofib programs keep their
code in them, 27 files with 533 tabs the scanner had read as prose). The
compiler-side scans are weak for this one: `-Wtabs` reports once per module,
a module that fails to parse hides its tabs, and the corpus typecheck tool
reached few components, so the text scanner is the record (907 corpus files,
322 nofib files, 24 testsuite files, haddock's html-test fixture Test.hs),
and the compiler confirms it after the fact; a code generator can write a
tab too: purescript's private happy-lib 2.0.2 wrote one before
`happyNewToken`'s `let cont i` line (happy 2.2 writes spaces), found by the
tier run in every parser it generated. Cabal-tests' parser fixtures keep
their `-fwarn-tabs`, data about other compilers with goldens that name it,
as they keep the old spellings. Tests about tabs keep theirs and are
compile_fail (T9723a, T9723b, read043, T9230 with a caret, T12610, T16270,
position002); CaretDiagnostics1 loses its tab case, since a lexer error
pre-empts every later diagnostic the test is about; werror's lexer-warning
sample is gone the same way. nofib's `-Wno-tabs` (boilerplate.mk, the shake
runner) and the libraries' `-Wtabs` cabal options are gone, the libtests
wrappers regenerated, and alex's `-fno-warn-tabs` pragma is deleted by
Hadrian's table instead of respelt. `manifest-tabs.rb` writes the manifest
notes from the scan.

An unrecognised pragma and a misplaced file-header pragma are errors with no
flag as well (2026-12-14, `DELETED-WARNINGS.md`): a `{-# NAME ... #-}` whose
name the lexer does not know (GHC-42044, with a suggestion when a known name
is close; the lexer reports it and skips it as a comment, so the parse goes
on, but the header pass, which lexes the file up to its first declaration,
throws what it meets, so a module's pragmas before that point are reported
first and alone) and a `LANGUAGE`, `OPTIONS_GHC` or `OPTIONS_HADDOCK` pragma
after the module header (GHC-28007, from the header scan in
GHC.Parser.Header, whose messages the pipeline passes through
`printOrThrowDiagnostics`, so the module stops before parsing and a later
error never shows: T20385A/B; `preprocess` wraps a thrown parser message in
`DriverPsHeaderMessage`, having panicked on any but a header parse error)
stop the module, under `-w` too. `HLINT` is the one pragma of another tool
accepted silently (`ignoredPrags` in the lexer); the hugs-era set GHC
ignored there (`OPTIONS_HUGS`, `OPTIONS_NHC98`, `OPTIONS_JHC`,
`OPTIONS_YHC`, `OPTIONS_CATCH`, `OPTIONS_DERIVE`, `CFILES`, `CONTRACT`) is
unrecognised like any other name, so bytestring, time and skein lose their
`CFILES` pragmas (Win32's stay). Measured with `build-warnings/sweep.rb
--flag unrecognised-pragmas --flag misplaced-pragmas --code 42044 --code
28007` (14 sites in 11 files of the test roots),
`tools/scan-corpus-pragmas.rb` (1,256 components, 6 sites in 3) and
`tools/scan-pragma-names.rb`, a text pass over every `{-# NAME` of the
tree and corpus, whose unknown names outside comments were CPP macros
(vector's `INLINE_FUSED`), HLINT (34 in 30 files) and the hugs set; every
`-Wno-unrecognised-pragmas` in the tree and corpus hid HLINT pragmas (the
compiler's own and hpc's went too, since the 9.14 bootstrap compiles them at
stage 0 and warns), and a generator can write the suppression
(unicode-data's ucd2haskell wrote it into every module it generates). A file
`#include`d after a module header carries its own header pragmas into the
body: pretty's test includes the library source (its pragmas sit under
`#ifndef TESTING` now) and hartel's prelude Fast2haskell.hs began with an
`OPTIONS` pragma, misplaced in every includer and ignored (deleted).
pragma001/002's `-w` canary is a rule that may never fire
(`-Winline-rule-shadowing`, in `-Wdefault`), since the
simplifiable-class-constraint warning is silent under GHC2024's
MonoLocalBinds. The sweep never parses a makefile test's source, and the
text scan's first run had listed GHC's retired `CORE`, `GENERATED` and
`INCLUDE` as known names, so Ppr046's `CORe` pragma, warned about for years
under `ignore_stderr`, showed only in the run (the rerun finds the three
names only in haskell-src-exts's own lexer tables and happy's benchmark
grammar).

An overflowed literal and an empty enumeration are errors with no flag as
well (2026-12-14, `DELETED-WARNINGS.md`): an integral literal that does not
fit the type it is used at, boxed, unboxed or extended, in an expression or
a pattern (GHC-97441; a literal with a leading minus is checked as the
negated value, so `-128 :: Int8` passes), and an arithmetic sequence of
integral or character literals whose bounds make it empty (GHC-10190; a
bound that is not a literal is not checked), under `-w` too; GHC wrapped the
literal and built the empty list. The fix is the wrapped value written out
(`-128#Int8` for `128#Int8`, the minimum `Int` as `-0x8000000000000000`, a
negative hex for an unsigned spelling of a negative `Int`), `maxBound`, or a
run-time conversion (`fromInteger 2316287658 :: Word8` in T5785, whose point
is the narrowing), and a test of the wrap itself is compile_fail with the
error (T9533, T9533b, T10246, extendedliterals02), with `-ws-32` and
`-ws-64` variants wherever the message names the `Int` or `Word` range. Both
flags were in `-Wdefault`, so the build log is the tree's record (no site)
and the corpus had no suppression; `build-warnings/sweep.rb --flag
overflowed-literals --flag empty-enumerations --code 97441 --code 10190`
found 70 sites in 23 testsuite files and `tools/scan-corpus-lits.rb`
none in 1,256 components. A GHCi test's expectation is regenerated before
the build by running its script through the previous compiler with
`-Werror=` for the flags and deleting the `[-W..., Werror=...]` brackets,
which leaves exactly the new format (T18172). extendedliterals01's
suppression was "needed on 32bit": on a 32-bit target the literals it hid
are errors now; this fork builds for x86_64.

A derived Typeable instance is an error with no flag as well (2026-12-14,
`DELETED-WARNINGS.md`): `Typeable` in a deriving clause, or a standalone
`deriving instance Typeable T` (of a promoted constructor or a data family
too), stops the module (GHC-90584), under `-w` too; GHC skipped it with a
warning in `-Wall`, every type having had its instance since 7.10, and the
instance is still skipped. The fix is textual: `tools/rewrite-dt.rb`
(`scan`, `fix`, `--corpus` for the manifest paths and vendored copies)
deletes the Typeable item of a deriving clause (the clause when alone), a
standalone declaration whose derived class is Typeable (a context naming
Typeable, as the compiler's own `deriving instance (Typeable p, ...) => Data
...`, is left), and then the Typeable import the file no longer needs: an
item, a declaration that listed Typeable alone, or a whole `import
Data.Typeable`, `import Data.Data` or `import Data.Dynamic` none of whose
exported names (read from base's sources) the code outside imports uses; a
CPP conditional this edit left empty goes with its lines. A text tool that
masks comments must keep `#` lines visible when it looks for an import's
continuation lines, since a blanked CPP line reads as an indented
continuation: the first run deleted `#endif` and the next `#if` with an
import and moved async's `import Data.Bifunctor` into a dead branch, which
only the tier build showed. `$S/shift-dt.rb` then moves `Base.hs:L:C`
positions in the expected outputs of the same directory for the deleted
lines, call stacks included. The sweep (122 sites in 59 test-root files) and
the corpus typecheck scan (1,704 sites in 213 components) confirmed the text
scan file for file, with no Template Haskell site; the deleting tool is the
record (240 tree sites in 107 files, 3,276 corpus sites in 884). A test
about Typeable deriving keeps its point without the clause (T7704, T8950,
TypeableAuto: the automatic instances answer `typeRep`), the flag's own test
is compile_fail with the error, and a pretty-printer test of OVERLAPS
pragmas on standalone deriving derives `Read` instead (Ppr013). Hadrian's
`hadrian/src/Settings/Warnings.hs` passes `-Wno-` flags to stage-1 packages
in two stage lists (nine packages carried `-Wno-deriving-typeable`), and the
`ghc -M` dependency step rejects an unknown flag before any module compiles,
so a warning-flag removal greps `hadrian/src` as well as the cabal files and
pragmas. Ruby traps met on the way: `String#sub` with a string replacement
reads `\5` and `\0` as back-references (use the block form), `scan` with one
capture group drops the other alternative's matches (group both), and a
`sub` call clobbers `$1`.

An identity conversion is an error with no flag as well (2026-12-14,
`DELETED-WARNINGS.md`): `fromIntegral`, `realToFrac`, `toInteger` or
`toRational` at a type `T -> T` stops the module (GHC-04214), under `-w`
too, except on a RULE left-hand side or in a SPECIALISE call (the `Nothing`
that `zapUnspecables` leaves in `dsl_unspecables`, where the two
`unsetWOptM` of the flag were) and in compiler-generated code (a
`dsl_generated` bit `matchWrapper` sets for a match group of `Generated`
origin: a newtype-derived `Integral` calls `toInteger` at its representation
type). The flag was outside `-Wall`, so nothing had measured it: a Hadrian
build into `_build-measure` with `"*.*.ghc.hs.opts += -Widentities"` is the
tree's record (62 sites), the sweep the test roots' (50) and a wrapper-root
corpus build the corpus's (294 in 159 files; the typecheck scan saw 267).
`tools/rewrite-id.rb` rewrites a site list by shape (`f x`, `f (e)`,
`f $ e`, `f <$> e`, `f >$< p`, `f >>> g`, `f . g`, `g . f`, `g . f $ e`,
`fmap f e`, `map f xs`, `map f . g`, a bare `f` to `id` with `id` added to
an explicit Prelude import; a composition's `. f` goes before a following
operator is considered, a mapping with the conversion and the operator after
them, each the tier runs' lesson) and drops an import item the file no
longer uses; a CPP macro instantiated at several types (binary's
`PUTSUM(Word64)`) is written out by hand, and a generator template serving
several types takes a conversion that is never an identity (alex's byte
conversion is `fromEnum` since 2026-12-22: its `fromIntegral` was `Int ->
Int` for a lexer whose `alexGetByte` yields `Int`, which the corpus wrapper
healed).

An unused type pattern is an error with no flag as well (2026-12-15,
`DELETED-WARNINGS.md`): a type variable bound by the patterns of a type
family or data family instance (a `type instance`, a `data instance`, an
equation of a closed family, an associated instance or default) and not used
on the right-hand side stops the module (GHC-40910 with the
`UnusedNameTypePattern` provenance), under `-w` too; a variable that occurs
twice in the patterns is an equality and counts as a use, the class variable
of an associated instance is used, and an underscore name is never reported.
The compiler reports the site at the equation's first type pattern, not at
the variable, and names the variable in the message. The fix is `_`,
accepted in every such position (a data or newtype instance head, a
GADT-style head, a kind annotation: `(_ :: _)`), or `_name` for a variable
an explicit `forall` binds, since a wildcard cannot be a telescope binder
and the binder occurs twice (telescope and pattern, or telescope and a
binder's kind): `tools/rewrite-utp.rb` does both from a site list
(`path<TAB>line<TAB>col<TAB>name`), reading the left-hand side forward to
its `=`, `where` or `::`, and logs each replacement for `shift-utp.rb`,
which moves the columns an expected output names after it on the same line.
A CPP macro whose argument serves a class instance head too takes `_name`
(vector's `deriveNewtypeInstances`), a Template Haskell test that builds an
equation from `mkName` strings names its variable `_a`, and a reified
instance re-spliced with its binders made explicit binds its kind variable,
so the source names it `(x :: _k)` (T8884). Measured with the Hadrian
measurement root (8 tree sites), the sweep (877 variables at 667 positions
in 357 test-root files; the code is shared with the other unused-binder
errors, so the sites are filtered by the flag's tag in the task outputs) and
a wrapper-root corpus build with the typecheck scan beside it (445 corpus
sites in 84 files; the scan found eleven the build had not reported, in
generic-random, ixset-typed and servant). Two defects of that measurement,
found by the first test run: the corpus site parser kept one variable per
position, where the compiler reports every unused variable of an equation at
the same position (254 names recovered by re-parsing the wrapper's logs;
`utp-sites.rb` is keyed by position and name now, and reads a long name the
message wraps onto its next line, which hid servant's `description` and
`responseContentType`), and the compiler's own sources are compiled by the
bootstrap compiler, whose check does not report a variable nested in a
pattern (`XRec (GhcPass p) a = XRecGhc a` passes GHC 9.14.1), so only
haddock's typecheck pass of a test run reads them with the fork's compiler,
stopping at the first failing module: `tools/scan-tf-text.rb` scans
`compiler/` and `ghc/` by text for such variables (168 sites in 13 files,
nearly all `(GhcPass p)` extension-point instances of GHC.Hs), and the
haddock command of a failed run, rerun from the repo root with
`--optghc=-fkeep-going` (35 s), confirms the sources clean. The testsuite
run then taught the rewriter three rules: a binder of an explicit `forall`
is renamed over the whole left-hand side from the `forall` itself, whether
it is reported inside its parentheses (`(x :: k)`), occurs only in the
telescope or three times (`forall dup dup dup`), since a wildcard binder is
an error and `-Wunused-foralls`' error does not exempt an underscore name
(`_b` keeps a should_fail test's GHC-54180 point and loses the GHC-40910
beside it); a site reported at a splice (`$(`, `[d|` with nothing before the
column) belongs to the spliced equation, rewritten in the quote or the
`mkName` string, never to the text at the splice (the first pass wrote `_`
into a quoted family head); and a should_fail test whose error a wildcard
would change takes `_name` (SimpleFail13's illegal family application,
SimpleFail2a's mismatched index). Outside the sweep's reach, found by the
run: `.bkp` files, a `.hs-boot`, GHCi scripts typing instances, TH builders
and reifiers (T6018th, TH_reifyDecl1), determ004, and haddock's html-test
and hoogle-test fixtures, whose refs are accepted.

A rewrite rule that may never fire, a rule whose left-hand side needs
equalities, a SPECIALISE pragma GHC cannot act on, an UNPACK pragma GHC
cannot honour and a strictness flag on an unlifted field are errors with no
flag as well (2026-12-15, `DELETED-WARNINGS.md`):
`-Winline-rule-shadowing`'s two checks (GHC-95396, the head or an argument
function might inline first; GHC-87502, another rule for an argument
function might fire first), `-Wrule-lhs-equalities` (GHC-53522),
`-Wuseless-specialisations` for a class method selector (GHC-93315) or a
NOINLINE function (GHC-38524), `-Wunusable-unpack-pragmas` (GHC-40091) and
`-Wredundant-strictness-flags` (GHC-55666, GHC-71444; GHC had it off by
default). Two refinements: a primitive operation's built-in folding rule
does not count as competing (`get_bad_rules` in GHC.HsToCore), since it
rewrites a literal argument only, so GHC.Internal.Prim.Ext's 43
cast-cancelling rules stay and T7287 loses its warning; and the "dubious"
SPECIALISE (GHC-66582, no dictionary specialised away) is accepted silently,
its check deleted, since GHC kept the specialisation for the dead-code
elimination of #25389. A class method's selector rule competes and has no
phase, so a rule on `arr`, `id` or `index` applied at a known instance can
never fire: ghc-internal's 16 Arrow and Category rules and adjunctions'
"tabulate/index" are deleted; so is a rule on base's `maybe`, `either` or
`fromIntegral` (conduit, unix-time), since an imported function's pragma
cannot be changed; a rule on the package's own function takes `INLINE [n]`
or `NOINLINE [n]` on it (conduit's `fuse`, `.|`, `runConduitPure`,
`runConduitRes`; hs-byteable; IfElse; the tests), and a rule whose argument
is a literal (`foo 1`) competes with `fromInteger`'s selector rule. The
UNPACK error simplifies the group retry of GHC.Tc.TyCl: a group with one
fails like a group with a kind error, is retried when a later group may
supply the instance (T3990c still unpacks through its type family) and fails
for good otherwise, so the strict and lax passes, `unpackErrorsFound` and
the flag's `setWOptM` are gone. Measured with the sweep (56 sites in 40
test-root files), a Hadrian build into `_build-measure` with
`-Wredundant-strictness-flags` appended (no site, since the root recompiled
only what had changed: see below) and again with the five
`-Wno-inline-rule-shadowing` suppressions dropped (118 sites, all
ghc-internal's; bytestring's Hadrian suppression was stale), the corpus
typecheck scan and a wrapper-root build (78 sites in 8 packages; the wrapper
missed unordered-containers' two bangs, which the scan found, and a
typecheck at -O0 sees no rule on an imported function, whose unfolding
-fignore-interface-pragmas hides, so the scan found 2 of the wrapper's 60
inline-first sites). The `-w` canary of pragma001/002 is a use of base's
deprecated `bitSize` now: `-Wdeprecations` is a warning category, not a
`WarningFlag`, and unlikely to go. A Hadrian measurement root reports only
the modules GHC recompiles: its recompilation check ignores warning flags,
so `*.*.ghc.hs.opts += -Wflag` on a root built earlier compiles nothing that
is up to date (4,910 of 5,110 stage-1 modules were skipped in the
unused-type-patterns measurement, 4,238 in this round's), and the live root
never recompiles an unchanged library module with a new compiler either; a
flag's tree count needs the root's `stage1` wiped first, as the identities
round's fresh root was, and a round that rebuilds Hadrian gets a clean stage
1 and shows the earlier rounds' latent sites: deepseq's `RnfArgs Zero a`, 18
URec and Sing data instances of GHC.Internal.Generics, the If, OrdCond,
MultMul, `&&` and `||` equations, ghc-experimental's `Tuple#` and `Sum#`
equations and Cabal's `Static System fnTy` were unused type patterns (39;
`scan-tf-text.rb` over `libraries/` and `utils/` found 29, rewritten to `_`,
and misjudges an operator-form equation, a GADT-style instance head, whose
constructor signatures quantify their own variables, so every variable of
such a head is unused, and a kind variable in a pattern's annotation), and
six bangs on unlifted fields were this round's own hidden sites
(Unicode.Bits, Stack.CloneStack, ghci's ResolvedBCO, binary's two UNPACKed
array fields, the compiler's FastMutInt); the declarations of wired-in types
are ignored for the wired-in definitions (Note [Declarations for wired-in
things]), so Integer's `IS !Int#` is never checked and stays.

MonoLocalBinds is hard-coded on (2026-12-15, `DELETED-EXTENSIONS.md`): a
local binding without a signature is generalised only when every free
variable it mentions is closed, and `-Wsimplifiable-class-constraints` and
`-Wgadt-mono-local-binds`, which fired only without it, went in every
spelling. A local binding used at two types, or passed where a rank-2
argument is expected (SYB's gfoldl and gunfold helpers, bytestring's
`builder` steps), takes a signature, whose type `-Wmissing-local-signatures`
reports with `-XNoMonoLocalBinds` (`tools/mlb-fix.rb`, `--tree` with
`--src DIR` for a test program; `mlb-fix-all.rb` over a scan); a variable of
the enclosing signature needs a top-level forall there, which then captures
every where-bound signature reusing the name (rename the outer one:
hledger's `n`), and a variable GHC prints as `a0` or `p0` is unsolved, never
a binder. A monomorphic local can turn a `fromIntegral` into an identity, an
error (time, ShellCheck). The measurement had three blind spots: a
NoMonoLocalBinds pragma overrides `-XMonoLocalBinds` on the command line, so
its module is measured only after the strip; Hadrian's keep-going stops at a
package's first failing modules, so a deep package (Cabal took sixteen
rounds) is measured by a one-shot typecheck of every module against the live
root's interfaces (`tools/oneshot-mlb.rb CMDLINE SRC HIDIR OUT`, the
command line copied from a failed compile in the log, `SIGS=1` for the
inferred types); and `typecheck.rb` read a component without
`default-language` as the fork's GHC2024, where Cabal takes Haskell98
(fixed). A fix in one corpus copy goes to every copy whose original is
identical (`tools/sync-copies.rb`). Tests whose point needed a
generalised local binding go (MutRec, T6078, T11339d) or become compile
tests (T11948). The tier runs then found, in four rounds, what the scan
could not reach: identities a monomorphic local creates in nine packages,
primitive's derivePrim macro (its local sizes take `Num t => t`), sites the
scan showed under codes filtered as the tool's noise (a 76037 or 04214 on a
line the fixer edited is real), and packages behind a failing module. A deep
package is fixed layer by layer with `typecheck.rb ... -fkeep-going` under
the new compiler for the errors and `TYPECHECK_GHC=` the measurement root's
stage-2 compiler with `-XNoMonoLocalBinds -Wmissing-local-signatures` for
the inferred types (its stage-1 compiler has no interpreter for Template
Haskell); `typecheck.rb` now ends a cabal field's comment at its own line,
where cutting the joined field at its first `--` had read cabal-install's
module list as one module.

The `-fwarn-⟨wflag⟩` and `-fno-warn-⟨wflag⟩` spellings, `-Wnot` and twelve
deprecated warning names are gone (2026-12-13, `DELETED-WARNINGS.md`): a
flag is spelt `-W`, `-Wno-`, `-Werror=`, `-Wwarn=` or `-Wno-error=` only,
`-w` alone turns everything off, and `-Wwarnings-deprecations` is
`-Wdeprecations`. An old spelling in an OPTIONS_GHC pragma is GHC-04924, on
the command line a usage error. Two generators still write the old spelling
into files the new compiler compiles, which no grep of the tree and no cheap
check sees: the alex on the PATH puts four `-fno-warn-` pragmas into every
lexer, and `dropUnusedTemplateImports` deletes the `unused-imports` and
`unused-binds` lines by their text and respells `missing-signatures` and
`tabs` to `-Wno-`; the bootstrap Cabal's `Paths_*` and `PackageInfo_*`
templates carry `-fno-warn-missing-import-lists`, which
`dropNoRebindableSyntax` respells. Either pass applies only after the stale
generated file is deleted (the four stage-1 compiler lexers, Cabal-syntax's
Lexer.hs, and the autogen `Paths_*.hs` with its directory's
`cabal_macros.h`); the stage-0 copies keep the old spelling until a clean
build, since the bootstrap compiler accepts it. The corpus alex copies write
`-Wno-` themselves (`-Wno-missing-signatures` alone since 2026-12-22), so
no corpus lexer needs a flag respelt. `lib/strip.rb` rewrites the old
spellings, `-Wnot` and the alias in corpus pragmas and cabal options
(`OLD_SPELLING`, `RENAMED_WARNINGS`); hspec-discover's generated Spec
header is edited in both copies, and `intree.rb` is rerun after a
library's cabal file changes.
Cabal's `normaliseGhcArgs` tables and Cabal-tests' parser fixtures keep the
old spellings as data about other compilers. Still deprecated and kept:
`-Wauto-orphans`, `-Wspace-after-bang` and the `-specializations` spellings.

`-Wunbanged-strict-patterns` is deleted outright (2026-12-12), its
diagnostic (GHC-21030) and check with it, and nothing replaces them: a local
pattern binding that binds an unlifted variable without an outermost bang
(`let I# y = x`) is accepted silently and matched strictly, as it always
was, since no thunk has an unlifted type (the unlifted-binding clause of
`ds_val_bind` in GHC.HsToCore.Expr; `looksLazyPatBind` went with the check,
and Pat.hs's import of GHC.Hs.Binds, its last use). The flag asked for a `!`
that changed nothing, so it is not an error: the fix would have been a bang
at every site (zero in the library build, five testsuite expectations). The
alternative it raised, a mandatory `~` on lazy pattern bindings, pays only
if an unannotated pattern binding becomes strict (`Strict`'s rule for
pattern bindings, in `decideBangHood`), a runtime semantic change no scan
can verify; the tree and corpus hold about 11,000 unannotated tuple pattern
bindings and 66 with a `~`. Not done.

Inaccessible code is an error with no flag as well: a pattern match whose
constructor brings a contradiction into scope, or an equation of a closed
type family that earlier equations overlap, stops the module, under `-w`
too. Derived instances are exempt through a bit of the local typechecker
environment (`tcl_report_inaccessible`, cleared in `tcMethods` for a derived
instance and copied into each implication), since deriving `Eq` or `Ord` on
an indexed GADT produces such branches; the generated-code bit cannot serve,
as `setSrcSpan` resets it at every real span. `-fdefer-type-errors` does not
defer the error, a given error reported outside the deferral path, and
`considerAccessible` does not silence it. A test whose point was the
pattern-match checker's treatment of such a branch loses it to the
typechecker: the branch goes, or the test becomes `compile_fail`.

A redundant pattern match is an error with no flag as well: a clause that
earlier clauses make unreachable, or a right-hand side the desugarer's
checker proves inaccessible (GHC-94210, beside the typechecker's GHC-40564),
stops the module, under `-w` too, and the checker now runs on every module
(`needToRunPmCheck` is `requiresPMC`), which a generated parser under `-w`
pays for (T20261, 5 percent more allocation). Never reach for
`considerAccessible` to get code past the checker: correct the match (delete
the dead clause, split the test, or scrutinise a parameter or a function
result the checker cannot see). The checker sees literal scrutinees and
bound values (`let [] = "a"`, `case True of`); a newtype cast in a scrutinee
is opaque to the solver (`core_expr` in GHC.HsToCore.Pmc.Solver), since
looking through it reported `case C "abc" of C v -> v` as redundant,
upstream's TODO. A module that fails prints its warnings beside its errors
(`throwErrorsWithWarnings` in GHC.Driver.Main.Hsc puts the logged warnings
into the exception; GHC dropped them), so a warning test turned compile_fail
keeps its other warnings. A run test's compile stderr is never compared, so
its sites show only in the testsuite run. hpc reports and Core dumps
regenerate with any compiler, since nothing in those passes changes; check
hpc sources under `-fhpc`, whose ticks hide guards from the checker.

The checker never approximates either: a match that needs more models than
`-fmax-pmcheck-models` allows is an error with no flag, GHC-61505, naming
the flag, and desugaring stops at it (the desugarer takes a module's
top-level bindings last first, so the last such match is the one reported),
since GHC's continuing with the unrefined model set could report a match as
non-exhaustive that is not, an error here, or miss a redundant clause, which
the precise check then finds (nofib's anna had one). The default is 10,000,
not GHC's 30: at 30 the limit was reached in 41 compiler modules, 28 files
of the test roots and 6 corpus packages, mostly by a nested or where-bound
match inheriting a large uncovered set, at 10,000 in five compiler modules,
one test and four corpus packages (three of them found only by the tier
runs, pandoc behind texmath). The default's value costs nothing for a match
under it (the compiler's modules allocate the same at 1,000 and 10,000);
what costs is the precise check of a match GHC throttled at 30, fixed by the
match, not the limit: the change added 12.9 GB to a one-shot typecheck of
the compiler's sources against HEAD's compiler, 9.1 GB of it three pragma
modules' precise checks (Coercion/Opt 6.5, gone since its restructuring),
3.8 the default's rise on the other modules (PrimOps 1.8), 0.3 the
restructured X86 CodeGen, which cost 19 GB under its pragma before
(haddock.compiler shows +14.8 percent against a baseline of 2026-11-27 that
the previous round already sat 8.5 above, +21 before Coercion/Opt's
restructuring: the perf notes are written only on a clean tree, so a
change's own delta is read from the previous round's test log, and that pass
costs about twice what a one-shot typecheck measures for the checker's work,
in both rounds), and the limit only caps what a pathological match spends
before its error (ConstantFold took 25 GB at a million). Three shapes defeat
any limit, and the fix for each: a guard chain or a table of view patterns
multiplies the uncovered set by the number of guards of every alternative
(ConstantFold's folding-rule tables are matched in chunks of five rules
tried in order, ShellCheck's `bashism` in three groups of fifteen equations
each falling through to the next, Coercion/Opt's `opt_trans_rule` in five
functions in rule order each falling through to the next, which needed
50,000 models and 6.7 GB as one function and pass at 100 with 0.2 GB apart,
and `caseRules` has one guard per equation); a string literal in a pattern
is expanded per character (ShellCheck's `asStr -> Just "test"`, pandoc's
`closes` and texmath's delimiters: compare the literal in a guard, one
boolean guard per rule, or raise the limit); a where-bound function inherits
its equation's uncovered set as long-distance information (texmath's
`matchedPair`, StgToCmm's `is_cmp_op`, and the vector helpers in the `where`
of `getRegister'`'s dyadic-MachOp equation in X86 CodeGen, behind forty
nested-pattern equations, which cost 19 GB under a 200,000 pragma: lift the
helper to the top level, or the equation itself, as `getRegisterDyadic`, 1.8
GB). A module whose need is sane carries an `OPTIONS_GHC
-fmax-pmcheck-models` pragma with the measured limit: two compiler modules
(Pmc/Solver/Types 20,000, Iface/Type 50,000), texmath's Typst writer
100,000, purescript's Entailment 50,000, pandoc's Docx reader 20,000. The
measurement is a one-shot typecheck of every compiler module with the stage0
compiler of the failed build and Hadrian's flags
(`tools/scan-compiler-pmc.rb`, `bucket-pmc.rb` for the limit each
needs, `scan-alloc-pmc.rb` for the cost), `build-warnings/sweep.rb` with
that compiler, and `external-packages/typecheck.rb` over every corpus
component with `TYPECHECK_GHC` set to it (`tools/scan-corpus-pmc.rb`;
the tool reads a component's `common` stanzas now, purescript's
default-extensions being in one); the tier runs still found the four corpus
packages that scan had missed (a tool failure, a false pass, a `common`
stanza, a package blocked behind another), so a typecheck scan is a first
pass, not the record. A restructuring of the native code generator or of a
folding-rule table is verified against HEAD's compiler, built in the live
root with `compiler/` stashed (`tools/build-head.rb`, 12 minutes; its
binary and libHSghc snapshotted, the root rebuilt afterwards):
`tools/asm-diff.rb` compiles the SIMD tests under two instruction sets
and 100 compiler modules at -O2 to assembly with both compilers, the limit
pinned, and compares byte for byte, with the compiler's allocation per
compilation (the X86 and ConstantFold rewrites of 2026-12-09: 288 files
identical, 171.9 GB on both sides); `scan-alloc-oldnew.rb` and
`attrib-pmc.rb` attribute the typecheck cost per module. Every SIMD test is
`module Main`, so each compilation needs its own output directory (a stray
`Main.hi` read by a parallel compilation shifts the uniques, and so the
labels, of everything after it), and a snapshot taken while a build runs can
be the new library: `cmp` it.

A pattern binding that binds no variable is an error with no flag as
well (`Just _ = e`, `() = e`, `[] = e`): a lazy one is a no-op whatever
the pattern's type, unboxed tuples included. A lone `_`, a bang, a
splice, and any pattern but `~p` under `Strict` are exempt; the `Strict`
case is the fork's, since the desugarer adds that bang after the renamer
reports (`isOkNoBindPattern` in GHC.Rename.Bind). Bang a binding kept as
an assertion; delete one that was a no-op. The renamer reports it, so
the module shows none of its typechecker diagnostics.

A pattern match that can fail is an error with no flag as well (GHC-62161):
the equations of a function, the alternatives of a `case`, `\case`, `\cases`
or multi-way if, and the guards of a pattern binding must cover every value
the checker cannot rule out, under `-w` too, and so must a lambda, a pattern
binding and a lazy pattern (the former `-Wincomplete-uni-patterns`, deleted
2026-12-07), and so must a record update (the former
`-Wincomplete-record-updates`, deleted 2026-12-09), so no match fails by its
shape and a runtime `PatternMatchFail` needs a `COMPLETE` pragma that lies
(exceptionsrun001's `IsR1`). The fix is a final alternative that calls
`error` (what the match did at runtime), a `COMPLETE` pragma when pattern
synonyms cover the type, or the real missing case; a catch-all after a bare
variable pattern is a redundant match, itself an error. A pattern binding
`Just x = e` becomes `x = case e of { Just x -> x; _ -> error ".." }`
(binders in a tuple when there are several, `!(x, ())` for a strict binding
with one, `!()` for none), a lambda `\(Just x) -> e` becomes `\case`
(`\cases` for several patterns) with a catch-all alternative on a new line,
and a lazy pattern `f ~(Just x) = e` a variable with the match in a `where`;
`fix-up.rb` of 2026-12-07 did the first two from the span the compiler
reports. happy's coerce mode binds a token's payload with a one-alternative
`case` (`$$`, or a plain `$n` on a token): `tokenCasesCatchAll` in
`hadrian/src/Rules/Generate.hs` and `tokLets` in the corpus happy-lib copies
add `_ -> notHappyAtAll` to a case on a `$$` pattern and leave a plain
variable's case alone, the checked-in happy outputs in the corpus carry that
shape, and a grammar's own `case $1 of` on a token needs a catch-all (alex's
Parser.y, GHC's Parser.y accessors through `unexpectedToken`). The checker
runs under `-fno-code`, so a sweep without a build finds the sites
(`sweep-ip.rb` of 2026-12-06: 926 in the testsuite, nofib and library
tests), but a warm Hadrian root never recompiles an unchanged library
module, since GHC's recompilation check ignores the compiler binary: wipe
`_build-lateccs/stage1` before trusting a library count for a new flagless
error.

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
the next multiple of 8 (git-annex is tab-indented). The build and the
testsuite run found what neither measurement could see: six sites in
ghc-heap's tso_and_stack_closures, which imports a sibling module the sweep
does not supply, and the 13 `tokenLiteral $n` actions of
language-javascript's happy grammar (both copies), since the generated
parser's `-w` pragma overrides the flag the wrapper appends, as any module's
`-w` does. A primed helper in a module without an export list is exported
(happstack-server's Validation, re-exported by Happstack.Server, clashed
with happstack-fastcgi's own), so it is where-bound there.

A record update that may fail is an error with no flag as well (GHC-62161 in
the record-update context, the code of every non-exhaustive match): an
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
(cmdargs's `Flag_` defaults, `mkTransStmt` in GHC.Hs.Utils, the `FunBind` in
GHC.Tc.Module's `it` binding); the compiler's Var setters match `Id {}` or
`TcTyVar {}` and panic otherwise, what the update did. The flag was in
`-Wall`, so the tree's sites hid behind `-Wno-incomplete-record-updates`
pragmas, found by grep (20 modules: 14 of the compiler with 23 sites in 11
of them, the other three stale; haddock's four, check-exact's and
ghc-internal's IntTable stale) and typechecked one-shot with the pragma
dropped and the flag forced (`tools/scan-iru.rb`, the stage0 compiler
and Hadrian's flags; `oneshot-iru.rb` chains modules whose interfaces
changed through a private copy of the build's, which the home-unit cheap
check cannot do for a DsMessage of the copy against the package's);
`build-warnings/sweep.rb --flag incomplete-record-updates --code 62161` for
the test roots (20 sites in 11 files, filtered on "In a record update", the
code being shared); `tools/scan-corpus-iru.rb`, which runs
`external-packages/typecheck.rb` over every component of the corpus with the
flag forced (15 sites in 4 packages; about 50 components the tool cannot
typecheck hide theirs, so the tier runs are the record); the testsuite run
found three more: two updates typed at the GHCi prompt (T11985, T22125; a
`.script` is outside the sweep) and one behind a `-Werror=` warning, which
does not stop the desugarer (overloadedrecfldsfail06b). A `COMPLETE` pragma
typed at the prompt is not carried to later statements (the interactive
context holds no complete matches), so an update through a synonym there
follows a positive match on it (`case e of { p@Point{} -> p { x = 3 }; _ ->
error ".." }`). The recompilation test RecompCompletePragma shows
recompilation through the error itself and a missing-signature canary, since
no COMPLETE-dependent warning is left.

The partial list functions are gone (2026-12-10): `head`, `tail`, `init` and
`last` are not in `GHC.Internal.List`, so not in `Prelude`, `Data.List`,
`GHC.List` or `GHC.OldList`, and the `x-partial` category went with them
(`-Wx-partial` parses as any custom category and controls nothing;
`DELETED-WARNINGS.md`). A use is written with `Data.List.NonEmpty`: `NE.head
(expectNonEmpty xs)` in the compiler (`GHC.Utils.Misc`; the `GHC.Prelude`
proxies are gone too), `maybe (error "head: empty list") NE.head
(NE.nonEmpty xs)` elsewhere, the error the function raised written out, a
`(x : xs)` pattern or a case on `nonEmpty` where the match already proves
the list non-empty, and `import qualified Data.List.NonEmpty as NE` after
the module's first import, since the last may sit under CPP. The sites were
found from HIE files, which name the function and the argument's span:
`build-warnings/sweep.rb --hie` for the test roots,
`tools/scan-hie-compiler.rb` (one-shot, Hadrian's flags) for the
compiler, `tools/scan-hie-corpus.rb` (`typecheck.rb` with
`-fwrite-ide-info`, over `bench:` components too) for the corpus;
`tools/hie-sites/` lists them (`hie-sites`, `collect.rb`) and rewrites
them (`rewrite.rb`: nested sites innermost first, a layout block a keyword
after the site opens re-indented, the names the replacement needs added to
the Prelude import list). The blind spots, each edited by hand: a module
Hadrian compiled with `-Wno-x-partial` (haskeline, parsec, filepath,
haddock-api, `ghc/`, text's RealFloat, ghc-boot-th's Ppr) or `-w`, a test
the sweep cannot typecheck alone, a generated parser (alex's LINE pragmas
misplace Scan.x's sites), filepath's template in OsPath mode (its String
branch defines `last` and `init` itself), a module with its own `error` or
`(.)` (ShellCheck, semigroupoids), a literal under OverloadedStrings
(`fromString`). happy's template matches its catch frames instead of taking
their head and tail (`dropUnusedTemplateImports`'s table in Generate.hs, the
corpus copies and their checked-in parsers) and the generated `happyReport`
drops its token with `drop 1` (`ProduceCode.lhs`). The tests of the four
functions went (list001's sections); T10501, break009 and print027 use other
bottoms or functions, json_warn's categorised example is gone, and a stderr
that showed the warning lost that block. The build then taught four things
the scans could not: the bootstrap compiler's base still has the four, so a
stage-0 module that defines its own (`GHC.Prelude.Basic`, `BooleanFormula`,
os-string's Word16, Cabal-syntax's compat Prelude) keeps its hiding clause
under `#if MIN_VERSION_base(4,23,0) .. #else .. #endif`, while a clause
hiding Cabal's compat Prelude's `head`, `init`, `last` or `tail`
(NonEmpty's, in both bases: HcPkg, cabal-install) stays as it is, since a
hiding scan by name cannot tell the two apart; ghc-internal's modules cannot
use the NonEmpty functions, which are base's own (Float's `dropLast`,
Monad.Fix's `listHead`, TH.Syntax's pattern guard on the reversed list), and
Float importing `GHC.Internal.Data.List.NonEmpty` closed a module cycle
through `Data.List`, `Storable` and `Read`; Hadrian links the bootstrap
compiler's Cabal, whose `Paths_*` template takes a directory's last
character with `List.last`, so `dropNoRebindableSyntax` in
`Hadrian/Haskell/Cabal/Parse.hs` rewrites that block and drops the
`Data.List` import (Cabal up to 3.14; the 3.16 template of the 9.14
bootstrap keeps the last character itself, and the rewrite applies only when
the old line is in the file, since its `where` block beside the new
template's own was a parse error on 2026-12-14); and Shake reruns no rule
for a code change alone, so a fix-up table applies only after the generated
file (and, for a Paths module, its directory's `cabal_macros.h`) is deleted,
and a table string must spell the generated text's backslashes doubled
(`\n`, `\t`). A flag strip over cabal files must remove the token alone: a
`ghc-options:` whose value sits on the next line is not empty, and the
manifest's own notes name the flags. The corpus's HIE scan covered only the
components `typecheck.rb` could typecheck, and the tier runs then failed in
test suites, benchmarks, Setup scripts and happy grammars that import the
four by name: `tools/xp-text-fix/scan-corpus-imports.rb` finds the
import items and hiding entries of the list modules over the corpus text
(each is an error of its own) and the bare uses in modules importing Prelude
whole, `fix-xp-corpus.rb` drops the items and entries and rewrites each bare
or alias-qualified use to `(maybe (error "head: empty list") NE.head .
NE.nonEmpty)`, adding the NE import and the Prelude names it needs, unless
the file binds the name itself or another import provides it (Data.Text,
Data.ByteString, Data.Vector; a mutable vector's init and tail), and
`verify-xp-sites.rb` rechecks every site against a nesting-aware mask and
reverts one in a comment, a string or a binding position, since the fixer's
mask missed a nested block comment, a quote inside a char literal, a string
gap and a pattern variable in a cons or infix constructor pattern
(ShellCheck binds `head`, `tail` and `last` as variables); a reverted
pattern variable's uses go back by hand. A RULES pragma is a comment to both
(Protolude's scanl rule takes `drop 1`); a re-exporting prelude loses its
export items (base-compat's four); a package that makes a prepositive
`qualified` an error gets the postpositive import (resource-pool); a module
with a whole import of a package-local prelude may get a redundant Prelude
item, which the build reports and `unused.rb` trims. The fixer is not
idempotent: once it has dropped a `hiding` entry, a second run sees a whole
Prelude import and rewrites the names that entry hid (dlist's own `head` and
`tail`), so a repeat run is checked against HEAD's hiding lists, and the
repair rebuilds each changed line from git's hunk against HEAD, rewriting
only the tokens qualified with an alias of a list module (`List.head`,
`Prelude.last`), since a line can hold both a list use and the module's own
name (`List.head (head . fromList)`, `head = Data.List.head`). An import
inserted after a file's first import can land inside a CPP branch
(bytestring's test template): it goes after the unconditional `import
Prelude`.

A misplaced documentation comment is an error with no flag under `-haddock`
(2026-12-17, `DELETED-WARNINGS.md`): a `-- |`, `-- ^`, `-- *`, `-- $` or
`{-| -}` that attaches to nothing (in an expression, on a `where`-bound
binding, before the imports, in an instance body) is GHC-94458, and a
second one for an entity GHC-05641, reported by the parser's Haddock pass,
so a module with one shows nothing else. Without `-haddock` the comments
are ordinary and nothing is checked; Hadrian compiles every stage-1
library with `-haddock` and the haddock tool always sets it, so the
libraries, haddock's fixtures and the testsuite's `-haddock` tests are the
sites, and a fresh measurement root with `*.*.ghc.hs.opts +=
-Winvalid-haddock` was the tree's record (a warm root recompiles nothing).
The fix is a plain `--`, which can expose what the doc comment had
absorbed: a line comment block continues over the following comment lines,
so its `-- *` bullets become section headings and a `-- |` on the next line
a comment of its own (bytestring's ReadNat, haddock's TypeFamilies
fixture): re-scan after every rewrite, by parsing one-shot (`ghc -c
-fno-code -haddock`; the parser's diagnostics print even when renaming
then fails). A `-- *` or `-- $` in prose is reflowed or indented
(`--   *`), since only `-- ` followed by the symbol is a doc comment.

A record update that only its type disambiguates, and a deriving clause
that leaves the choice between DeriveAnyClass and
GeneralizedNewtypeDeriving to GHC, are errors with no flag as well
(2026-12-17, `DELETED-WARNINGS.md`): GHC-02256, an update whose field set
more than one type in scope has, which GHC resolved by the type pushed in
or a signature on the record expression (the mechanism still picks the
type, so no knock-on error follows), and GHC-20042, a newtype deriving a
class stock deriving cannot handle with no strategy, under both
extensions, GHC2021 and GHC2024 turning GeneralizedNewtypeDeriving on, so
DeriveAnyClass alone is enough. Module qualification separates fields of
different modules only; for one module's types the fix is a field only
one type has (`x { f = 3, g = g x }`) or a constructor (`h (R { g = y }) =
R { f = 3, g = y }`). The error stops the module in the typechecker, so a
test that also showed unused imports loses them (overloadedrecfldsfail06).
Both were default-on, so the tree had no site; the sweep found 12 in the
test roots, the run one more behind a sibling module (T5462Yes2), and
`tools/scan-corpus-af.rb` none in 1,256 corpus components.

A binding that shadows another is an error with no flag as well
(2026-12-17, `DELETED-WARNINGS.md`): GHC-63397, a local binding, a pattern
variable, a type variable of an explicit `forall` (a nested `forall a.`
inside a signature whose `a` is implicitly bound counts) or a rule binder
named like an enclosing local binding, a top-level definition or an
unqualified import, under `-w` too. Exempt are an underscore name, a
variable named like a record field (puns are always on since
2026-12-23), the binders of a GHCi prompt
statement (`let x = 2` after `let x = 1`; Note [Shadowing at the GHCi
prompt] in GHC.Rename.Bind, the bindings inside still checked) and derived
code (the `tcl_in_derived_code` bit). The fix is a new name for the inner
binding, never for the outer: `tools/hie-rename/` renames each site's
binder and every occurrence of the same Name from HIE files (`HieNames.hs`
dumps them, `sites.rb` reads a log, `rename.rb` writes `x'`, `x''`, then
`x1`, `x2`, avoiding the names of the enclosing declaration, the top-level
definitions and the import lines; a pun becomes `C {x = x'}`). Its traps,
each found by a build: HIE leaves out the operand of some backtick
sections, left sections, a record update's target and whole statements of
some `do` blocks, so a missed use silently means the outer binding where
the types agree (the solver's `new_inerts`, basement's sort, count-deps):
`unrecorded.rb` lists every token of a renamed name HIE did not record,
read every hit; a quasiquote's text is never in HIE (hamlet's `^{embed}`);
under CPP a new prime before a macro on the same line stops its expansion,
traditional CPP reading the prime as a character literal (`cpp-prime.rb`;
BreakArray's `SIZEOF_HSWORD`, `bci_*` in ByteCode.Asm); a numbered name can
hit an import the file never names (`x2` is a register of the AArch64,
RISC-V and LoongArch code generators: `lhs`/`rhs` there); deleting a local
operator can expose a different import of the same name (Iface.Type's
local `(<>)` hid Outputable's, not Semigroup's); the layout trap of
`layout-shift-um.rb` applies, and `hie-rename/layout.rb` pairs the k-th
layout keyword of the old and new line, which the older tool did not.
Measured by a fresh measurement root with `-Wname-shadowing
-fwrite-ide-info` (5,869 sites; a parallel Hadrian log interleaves
diagnostics, so `sites.rb` takes the name the source has at the column),
but happy's `-w` pragma hides every generated parser: regenerate with the
nix happy and typecheck with the pragma dropped. happy's error-recovery
template rebinds `i`, `tk`, `st`, `sts`, `stk` (Hadrian's table and the
corpus happy-lib templates rename the outer arguments, and
`GET_ERROR_TOKEN`'s case binder), and a grammar's `>>= \ $1 ->` rebinds a
semantic value (`grammar-lambdas.rb` writes `x1`, `grammar-last.rb` the
`$>` that meant it); the fork's uni-pattern rewrite left `let (l, s) = case
e of { Loc l (Tok s) -> (l, s); ... }` in places (`tuple-case.rb`). The
test roots: the sweep with `--hie` (2,317 renames), then the run, whose
sites (plugin packages, ghc-api programs, GHCi scripts, should_fail
programs) `map-log.rb` maps back and `units.rb` typechecks with the
measurement compiler for HIE; many should_fail tests reuse a type variable
in a nested `forall` and lose their own error to the renamer's, so the
inner binder is renamed, and tests about shadowing are compile_fail. The
corpus: `scan-corpus-ns.rb` and `corpus-hie.rb` (3,725 renames), then a
build through a wrapper root over the measurement compiler
(`tools/make-wrap-root-ns.rb`, which writes HIE per invocation; cabal
passes a response file, `@file`, so the wrapper cannot look for `--make`)
for what the scan could not typecheck (277 more), `wrap-dump.rb` reading
its logs. A module's `-Wno-name-shadowing` pragma overrides the flag the
wrapper appends, so the strip comes before the wrapper build, and a
package the build blocks is unmeasured: the first wrapper build stopped
at basement (an unused binder of my own rename) and the strip came after
it, which left hledger's nine sites to the tier run and a second wrapper
build. cabal-testsuite's drivers and fixtures are compiled at test time
only (37 files, found in two harness rounds and a text scan
for a local `log` and a `<-` rebinding a name; the harness's own `log`
shadows Prelude's). RebindableSyntax being on, a local `(>>=)` or `(-)` for `do` or
literal desugaring now collides with the imported one: hide the import or
use a class (NegativeLiterals' levity-polymorphic `Minus`).

A noncanonical Monoid, Applicative or Monad instance is an error with no
flag (2026-12-18, `DELETED-WARNINGS.md`, the two noncanonical flags): a
`mappend` other than `mappend = (<>)`, a `return` other than `return = pure`
and a `(>>)` other than `(>>) = (*>)` (any qualifier, but not eta-expanded:
`mappend x y = x <> y` is reported), and a `(<>)`, `pure` or `(*>)` defined
through `mappend`, `return` or `(>>)` (GHC-50928, GHC-22705), under `-w`
too. GHC's check of the superclass side matched only the alias (`pure =
return`); the fork's `isEtaAliasMG` in GHC.Rename.Module also catches the
eta-expansion, prefix or infix (`pure x = return x`, `x <> y = mappend x y`,
`a *> b = a >> b`), since with the only subclass definition allowed such a
method calls itself, a loop GHC compiled silently (simpl017's `pure x =
return x`). The fix: delete a duplicate; where the superclass side was
defined through it, move the body there first (`pure = return` beside a real
`return`, a specialised `(>>)` beside no `(*>)`); beside a derived Monad
with a hand-written `pure = return` Applicative, derive Applicative too
(acid-state, jmacro). A `(>>)` that disagrees with `(*>)` (T4524's `Unknown
>> k = k`) is deleted, `(*>)` being the operation. A should_fail test whose
own error is the typechecker's is made canonical, since the renamer's error
pre-empts it. Measured with the sweep (both flags forced: 25 monad sites in
13 test files, 8 in 6 nofib files, 3 monoid in 2), `tools/scan-corpus-nc.rb`
(32 monad and 20 monoid definitions in the corpus and its copies) and a text
scan of instance bodies for what neither typechecks (the eta forms, GHCi
scripts; hsc2hs's BDD.hs, which only libtests compiles); the compiler and
libraries had none, the monad flag being on for every stage-1 package. The
flag was also set positively, in Hadrian's `Warnings.hs`, 13 in-tree cabal
files and 52 corpus ones (50 by the strip, two libtests wrappers by
`intree.rb`), each an unrecognised flag now; Cabal-tests' parser fixtures
and zinza's template fixtures keep it as data.

A Unicode explicit bidirectional formatting character (U+202A to U+202E,
U+2066 to U+2069) anywhere in a source file is an error with no flag
(2026-12-18, `DELETED-WARNINGS.md`): in code, comments and literals alike,
in the text the parser reads (after CPP and unlit), under `-w` too
(GHC-03272, `PsErrBidirectionalFormatChars`, thrown in
GHC.Driver.Main.Passes before the parse, so a module with one shows nothing
else). A literal writes the character as an escape (`"\x202E"`). The check
precedes parsing, so a text scan is the record: `rg` over the tree and the
corpus found only T20263 and three corpus data files no compiler reads
(texmath, typst-hs and pandoc test and translation data). The flag was in
`-Wdefault` and set nowhere.

A SPECIALISE pragma with several comma-separated type signatures is an error
with no flag (2026-12-19, `DELETED-WARNINGS.md`): `{-# SPECIALISE f :: Int
-> Int, Double -> Double #-}` stops the module in the parser (GHC-73026,
`PsErrSpecMultipleTypeAscription`, fatal, under `-w` too), as the expression
form already did (GHC-62037); the fix is one pragma per signature. The
parser builds `SpecSigE` for a single signature and was the only producer of
`SpecSig`, so that constructor is gone with every case on it (renamer,
typechecker, quote, HIE, printers, haddock-api, check-exact), `AnnSpecSig`'s
`ass_dcolon`, `SpecialiseSigCtx` and the non-overloaded warning (GHC-35827,
outdated); `SpecPrag` and its Note remain for SPECIALISE instance pragmas. A
text scan for a comma at bracket depth 0 after a SPECIALISE pragma's `::` is
the record (the flag was in `-Wdefault`): stringsearch's KnuthMorrisPratt
(both copies) and two printer tests; haskell-src-exts's own parser examples
keep the form as data.

An unused package is an error with no flag (2026-12-20,
`DELETED-WARNINGS.md`; on by default from 2026-12-08): a `-package` or
`-package-id` flag naming a package no module of a complete home unit
imports a module of stops the run at dependency analysis, before any module
compiles, under `-w` too (GHC-42258, naming the home unit). A unit is
complete only when the session's targets are the ones `ghc --make` or
`ghc -M` took from the command line (`setDeclaredTargets`, recorded in
`hsc_declared_targets`) and one of them is the unit's (Note [The
unused-package check] in GHC.Driver.Make): every cabal component (cabal
passes `-hide-all-packages`, one `-package-id` per `build-depends` entry and
every module) and every stage-1 package's Hadrian dependency step
(`FindHsDependencies`, `ghc -M`). GHCi, `ghc -e`, `runghc` and GHC API
programs that set their own targets (hie-bios loads one file of a project,
or a file into a unit it does not belong to) are never checked, nor a
`-unit` without targets, a one-shot compilation or the stage-0 copies the
bootstrap compiler builds. A package is used if a module imports one of its
modules (`import M ()` counts, the way to record any other use: a Backpack
signature's filler, `import H ()` beside `mixins: impl (H)`; a package
serving a C header, T16521's `import System.Process ()`; a re-export cabal
records in the registration but does not pass as `-reexported-module`,
bkpcabal07's `import Prelude ()` in a signature, T22333's `import LibB ()`),
if it provides an `-fplugin`, or if the unit re-exports one of its modules
with `-reexported-module` (template-haskell's
`import GHC.Internal.TH.Syntax ()` covers its Hadrian dependency on
ghc-internal); an ambiguous import uses every unit it could mean (cabal05
keeps its single error). A package a GHC environment file exposes
(`exposeEnvPackageId` names its flag `-package-env`), an indefinite unit
instantiated on the fly and a package without exposed modules are never
reported. Cabal's `Setup -v0` passes `-w`, which hid ten testsuite tests'
unused packages until the error ignored it (bkpcabal01, bkpcabal07, T14304,
cabal04, cabal05, cabal06, cabal08, cabal09, recompTHpackage, T22333): a TH
quotation needs no template-haskell dependency here. A custom `Setup.hs` is
compiled with every package of its `setup-depends`, so that stanza names
only what the script imports. The in-tree sites are measured without a build
from `_build-lateccs/stage1/**/.dependencies.mk` (the `.hi` paths
`-include-pkg-deps` writes, after CPP) against the `/* package */` blocks of
the component's `cabal_macros.h`
(`build-warnings/intree-unused-packages.rb`); a platform-conditional use
(haskeline's and runghc's `process`, process's `directory` and `filepath`,
Windows only) gets an `if os(windows)` guard, not a removal. The corpus's
sites were measured on 2026-12-08 by a warning-mode build through a wrapper
root appending `-Wwarn -Wunused-packages` (`tools/make-wrap-root-upk.rb`,
which overrides `-w` and needs a compiler from before the removal), then
`external-packages/trim-deps.rb` on its logs and the dist's plan.json files,
which drops the entries from the component's stanza and resolves the kinds
the check cannot see: a dependency used only through its version macros has
every `MIN_VERSION_x(..)` resolved for the version the corpus pins and is
then dropped, one in a shared `common` stanza moves into the stanzas of the
components that import it, one kept for `reexported-modules` gets
`import M ()` of a re-exported module in the library's first module. Now the
build is the measurement: the error stops a component, so a tier run finds
one site per component and round.

A module marked Trustworthy that safe inference finds safe is an error with
no flag (2026-12-31, `DELETED-WARNINGS.md`): GHC-19244, thrown in
`tcRnModule'` of GHC.Driver.Main.Passes after the typechecker, under `-w`
too. The fix is `Safe`, which cannot break an importer, since the module was
trusted already, and needs no second round, since its imports were found
trusted by the same inference. A module with RULES is exempt, since `Safe`
drops them (`checkRULES` marks it unsafe for inference, so it needs no case
of its own), and nothing is inferred for an hs-boot file (below). A module
that declares no level is not reported, and one with DerivingVia,
TemplateHaskell or GeneralizedNewtypeDeriving, the last of which GHC2021 and
GHC2024 turn on, is never inferred safe. Measured with the still-flagged
compiler by a one-shot typecheck of the 314 tree modules that say
Trustworthy (`tools/oneshot-tree.rb` with `--arg -fforce-recomp`, without
which it skips an up-to-date module, and
`--arg -this-unit-id --arg ghc-internal`; 9 sites, all in ghc-internal and
hidden by Hadrian's `-Wno-`), `typecheck.rb` over the corpus components that
hold such a module (30 sites; the tier runs found three packages more:
time-compat, whose cabal file marks every module through
`default-extensions`, which no grep for the pragma sees and whose error
names no line, extensible-exceptions, whose cabal file has braces, which the
tool does not read, and rere, which `check.rb` hides behind the rows it
blocks) and `build-warnings/sweep.rb` (7; the testsuite run found three
more, in the package that safeHaskell/check/pkg01 builds with a Makefile).
Win32's 50 or so such modules cannot be compiled here and are unmeasured. A
test that needs a Trustworthy module earns the mark with
`import System.IO.Unsafe ()`.

The mark of an hs-boot file is a promise about its module, and is checked
(2027-01-01; Note [Safe Haskell and hs-boot files] in
GHC.Driver.Main.Passes). A marked one whose module has another mark, or
none, is an error with no flag (GHC-51673), reported when the module is
compiled. Nothing is inferred for one without a mark, so a Safe module
cannot import it (GHC-44360, whose message names the hs-boot file), and an
unmarked module that does is not inferred safe. GHC inferred it safe from
its declarations, so a Safe module could import an Unsafe one through it.
The recompilation check compares the two marks as well (`checkBootSafeMode`
in GHC.Iface.Recomp), since nothing else compiles a module again when only
its hs-boot file changes. Of 242 tracked boot files, 12 had a mark and two
of those the wrong one; four modules lost an inferred level, and one module
in two copies (megaparsec's Class) stopped compiling.

`import safe M` in a module marked Trustworthy or Unsafe is checked whatever
extensions are on (2027-01-01; Note [Safe imports when inference has failed]
in GHC.Driver.Main.Passes). GHC skipped every import check of a marked
module once safe inference had failed, which GeneralizedNewtypeDeriving,
DerivingVia or TemplateHaskell makes it do by being on, so under GHC2021 and
GHC2024 the keyword checked nothing. Nothing in the tree or the corpus was
affected: outside the Safe Haskell tests, missingh alone compiles an
`import safe`, in Safe modules.

## Negation

LexicalNegation is hard-coded on, and NegativeLiterals went with it
(2026-12-26, `DELETED-EXTENSIONS.md`): a minus sign with whitespace or an
opening bracket before it and neither after it is a negation, any other is
the operator, so `f -x` is `f (-x)`, `(- x)` a section and `x = - 5` a parse
error. A prefix minus binds tightest, where Haskell 2010 gives it precedence
6, so a negation or negative literal that begins the left operand of an
operator above 6 is an error (GHC-88747, in a left section GHC-46878; Note
[Negation and tighter operators] in GHC.Rename.HsType): write `-(x ^ 2)` or
`(-x) ^ 2`. `*` and `/` are exempt, by name, but do not hide the minus from
an operator after them (``-a * b `mod` c``); patterns are not checked.
statistics' Weibull.hs had the silent change (NaN) at two expressions.

A negative literal calls no `negate`, so `import Prelude (negate)` for `-5`
alone is an unused import, about 435 files at the removal, `-0` and `-0.0`
excepted. The value differs where `fromInteger (-n)` is not
`negate (fromInteger n)`: `Data.Fixed` and clock's `Seconds` round down
(`-38.001 :: Centi`; no use in the tree or corpus), and a test's own
`negate` is not seen (dsrun009, rebindable2 to 5). Only running the tests
found those; no typecheck does. Under the bootstrap compiler stage 0 gets
`-XLexicalNegation`, which has no guard: a stage-0 module that needs it
fails at stage 1 only.

`tools/neg-tokens/` reads GHC's own token stream (`scan.rb`, `report.rb`;
`rewrite.rb` applies the meaning-preserving edits), which a grep cannot
replace. It needs a `ghc` package that still has the extension, so the
bootstrap compiler builds it (the command is at its top). A newly fetched
package needs the scan before its first build.

It cannot see a minus the source does not hold, and the build and the
testsuite found those: a CPP macro (nucleic2's `#define _NEG_ -`, whose
`(_NEG_ (e))` became a section; it is `negate` now), and hsc2hs, which
writes a negative constant as `(-1)`, so an `.hsc` file imported `negate`
with no minus sign in it (three of unix's). A generated parser is the same
case: happy's template has a `(-1)`, for which the grammar's header imported
`negate` (hpc, pretty-show, language-javascript). An unused import is found
with GHC's tokens too: a text scan took `P.negate` for a use (Data.Text) and
lost its place at a `--` inside a string (crypton's ECCSpec).

## Removing an extension

The inventory of sites, from the removals done so far:

- Constructor in
  `libraries/ghc-internal/src/GHC/Internal/LanguageExtensions.hs` (which
  also removes it from template-haskell: note it in
  `libraries/template-haskell/changelog.md` and expect the
  `interface-stability/template-haskell-exports` stdout to change). The
  `extensionName` table in `GHC.Driver.Flags`, the edition lists and
  implications in `GHC.Driver.DynFlags`, the `-fglasgow-exts` list with
  `what_glasgow_exts_does.rst`, any lexer `ExtBits`, and `xopt_...` helpers.
- The gates. Grep the helper names as well as the extension (several call
  sites hid behind `check_data_kinds`), positional constructor patterns when
  a type loses a field, and comments and Notes with a syntax-shaped regex
  (the last `f (n+1)` lived in a Note example). A compiler module may itself
  use the feature under a pragma: the compiler is GHC2024, so an extension
  outside it needs the Hadrian stage 0 flag.
- A removed diagnostic constructor leaves its code line in
  `GHC.Types.Error.Codes` as `Outdated NNNNN`; never delete the line. A
  warning flag constructor lives in three `Flags.hs` lists plus
  `wWarningFlagsDeps`.
- `testsuite/tests/driver/T4437.hs`: `expectedCabalOnlyExtensions` gains
  every name GHC drops but Cabal's `KnownExtension` keeps.
- Pragmas: grep the bare name with no `-w` and no `\b`, since `-XName` and
  `NoName` have no word boundary; cover `.hs`, `.hsc`, `.lhs`, `.cabal`,
  GHCi `.script` files, `all.T`, `OPTIONS_GHC` pragmas, expected outputs,
  and the library test directories the testsuite runs (`base`, `ghc-heap`).
  After a strip, compare HEAD and the tree for pragmas left empty.
- Docs: the `docs/users_guide/exts/` page keeps describing the behaviour
  without its `.. extension::` directive; also the toctree, `control.rst`,
  `using-warnings.rst` and `expected-undocumented-flags.txt`.
- Testsuite: delete tests that only showed the flag off; convert a
  `compile_fail` whose program is now accepted. Pre-shift the expected
  outputs with a hunk-aware script keyed on `basename:L:C` (a multi-name
  pragma edited in place is a one-line replacement, not a deletion), then
  check by hand what the shift cannot see: `(line N)` in hint text, HIE
  query points hard-coded in the sources, `.hs:NN:` literals in tests, the
  showIface stdouts (every edition-list change shifts nine of them) and AST
  dumps, which print record fields positionally. A GHCi expectation can be
  regenerated before the build by running the new script through the old
  stage 1 ghci with `-XName` added to the testsuite's flags.
- Corpus: the `REMOVED` list (or `RENAMED`) in
  `external-packages/lib/strip.rb`, the working copies stripped
  (`Strip.tree` over the manifest paths and `projects/*/vendored/*`), the
  `haskell-src-meta` edit, and `manifest.yaml`'s `patched` field for any new
  deviation, all committed with the removal.
- A hard-coded-off removal also takes the syntax out: tokens, AST
  constructors, Template Haskell constructors, and the in-tree users
  (ghc-internal and base are Haskell2010 and may rely on the extension
  without naming it). Finding reliance on a layout or typing rule needs a
  parse or typecheck comparison, not a grep: compile each module with and
  without the flag under the bootstrap compiler and diff the dumps.
- Before a typing-level removal, measure the blast radius first: typecheck
  every testsuite source and tree module with the flag forced and count what
  breaks. That measurement is what withdrew OverloadedStrings.

## Shell and scripting pitfalls

- zsh does not word-split unquoted variables, and `${x:+a b}` is one word:
  spell flags out or pipe through `xargs`. Quote globs such as
  `--include='*.hs'`.
- Never `pgrep -f` or `pkill -f` a pattern that appears in the tool call's
  own command line; it matches the call's shell and kills it. Use pids or
  `pgrep -x`.
- Never edit a file with `ruby -i -pe` and a regex containing `#{}` or
  backslashes: a failed run truncates the file to zero bytes.
- A Ruby `<<~` heredoc strips the common indent of the replacement text too;
  use `<<-` with flush-left content, or plain strings.
- `nix develop --command ... | head` hangs when `head` exits early; write
  the output to a file instead.
- The GHC GitLab wiki and the ghc.nix pages sit behind Anubis, so fetching
  them returns a challenge page. The ghc.nix sources are in the nix store
  (`nix flake metadata` prints the path). The ghc-proposals Markdown is
  fetchable from raw.githubusercontent.com.
- `git grep` never descends into submodules.
- Reverting an old removal with `git revert --no-commit` conflicts in every
  shared list and undoes incidental work shipped in that commit; resolve
  from HEAD's text and check the staged diff against the parent shows only
  later commits' work.
