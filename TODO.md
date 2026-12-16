# To Do

## Failing tests (2026-12-16)

Tests that fail now and did not fail on the fork's first test run (taken as
the fork point's state), or whose cause is open. Addressed one at a time,
first; the cabal-testsuite items join its pending repair commit.

- Closed, not reproduced (2026-12-16): a cabal-testsuite GHCi server (`ghc
  --interactive` with the cabal-testsuite package) can grow without bound
  and hold the harness: 49 GB on 2026-12-15 (an orphan of a killed run),
  27 GB after 45 minutes in the clean-build run of 2026-12-16, which
  stopped tier 2 at its 3,600 s bound. Seven harness runs as check.rb runs
  it (the corpus ghc first on PATH, stdin an open pipe), with every result
  shown, all ended in about 150 s with the two known failures, no server
  above 2 GB; closed at the user's word. The harness never changes a
  server's directory, so its cwd names nothing: drop `--hide-successes`
  and the hung test is the one without a result line.
- Done (2026-12-16): the tests that need an external site, found by
  running tiers 1 to 3 in a loopback-only network namespace against the
  online run, are gone or not run (the user's choices): cabal-testsuite's
  two GitHub clones and three stackage.org imports deleted; cabal-install's
  zlib clone, `cabal update`, haddock-project test and problems (common)
  (which needed Hackage's filepath) deleted, its integration tests given a
  config without a repository; http-client runs spec-nonet only, without
  its two redirects to example.com (`test_suites`, `test_runs`);
  http-client-tls is built, not run. dbus's TCP tests need a configured
  interface only.
- Done, pending the cabal-testsuite commit (2026-12-16; 17 failures to 5):
  the SetupHooks goldens shifted to the moved `rules` lines; `mdo` replaced
  by `mfix` over the forward-referenced rule identifiers, C2HsRules' two
  actions lifted to the top level (a static form names top-level bindings
  only, upstream since proposal 732), its myChs inputs and RuleOrdering's
  generated modules given the imports they now need;
  SetupHooksMissingRuleRes' `action` given a signature; Includes3's
  signature given its kinds; ReexportedModule's PackageB back to upstream's
  import list.
- Done, pending the same commit: postCheckoutCommand and
  NewBuild/CmdClean/CleanSourceRepositoryPackage clone ekmett/void (v0.7.4
  for the first; Haskell98, base only) in place of bytestring 0.10.9.0 and
  haskell-hvr/Only, whose cabal files name removed extensions, which the
  solver rejects (the user's choice over accepting the failures or teaching
  Cabal the hard-coded-on extensions). 17 failures to 3.
- cabal-testsuite, Backpack Indef2 and MultiRepl/ReexportedModule: a library
  without `base` cannot load the implicitly imported `GHC.Essentials`,
  upstream GHC's behaviour since before the fork point; acceptable unless
  fixed upstream.
- Done, built and verified (2026-12-16): T5634 passes with the loader fix
  (`loadDLLs` loads in list order); bytestring-tests pass with the lazy
  `breakEnd`; binary-tests pass with the prim TyCon fingerprints from
  GHC.Types (new test TypeablePrimTyConFingerprint; T16980 and T18263
  accepted, uniques one lower).
- Done: the other expected-failure rows fail for reasons outside the
  compiler. clock's `properFraction` for Seconds returns `s+1` for every
  negative second count, so `truncate` of exactly -1 s is 0 (its own bug;
  the fork changed only its imports and a Storable peek's Int64-to-Int64
  conversions); attoparsec's t_iter meets text 2.1.4 decoding continuation
  bytes as leaders; haddock-library-tests' four fixtures are upstream's
  named failures; th-compat predates the abstract Q (7bf9e3c51c, before the
  fork point); cabal-install's haddock-project test solves against Hackage
  (async-1.4); pandoc's two citeproc tests follow the newer citeproc
  allow-newer admits (failing since 2026-11-22); http-client-tls hits
  badssl.com; the three unsolvable rows are solver conflicts.
- Done: fresh tiers 1 to 3 on the pending tree (718, 1,638, 1,465 s);
  unix-tests passed; haskeline-tests' pty test failed once in tier 1 on its
  20 ms read window (passed on three reruns).
- Done: pandoc hid two more failures since 2026-11-30: the import pass
  (7479554caa) put the Prelude preamble into the .hs files its org tests
  include as text (6466-*.hs, 3510-src.hs); restored to pristine.
- Done (2026-12-16): audit of the files the import pass of 7479554caa
  edited. Against the dist's .hi files and the cabal files' module paths,
  370 edited files are compiled by no component of a built package; all
  but pandoc's five are examples, benchmarks, tools, Win32 modules and dead
  code, which need the imports if ever built, and two unread
  extra-source-files. No other test reads one as text; the tier results
  agree. CLAUDE.md notes the trap beside `add.rb --fetch`.
- Done: cabal-testsuite's three ProjectImport tests that fetch a
  stackage.org cabal.config failed on HTTP 502/522 in the tier runs and
  while the site stayed down; committed over them with the user's
  permission (2026-12-16).

## Removals

Work items for the flagless-error treatment (`DELETED-WARNINGS.md`): the flag
goes in every spelling, its diagnostic becomes an error with no flag or is
deleted, and the tree, the testsuite and the corpus are made clean in the same
commit.

Each item is done as a removal commit in the shape of the previous ones and
Moved from this list to the Done section below when it lands.

- `TypeFamilies`: hard-code on. It is in no edition today, so 163 corpus
  packages and 1,598 testsuite files name it; type family declarations and
  instances, associated types and data families are always available, the
  strip drops the pragma, and a test of the flag being off goes.
  `TypeFamilyDependencies` stays a separate flag unless measured.
- `GADTs` and `GADTSyntax`: hard-code both on (GADTSyntax is in GHC2021,
  GADTs in GHC2024): the constructor-signature declaration form and the type
  refinement on matching are always available, existential and
  constraint-carrying constructors need no flag, and a test of either flag
  being off (the "Enable the GADTs extension" errors) goes or becomes a
  plain test of the feature; 122 corpus packages name GADTs.
- When `-haddock` is on, `-Winvalid-haddock` is an error with no flag:
  documentation comments (`-- |`, `-- ^`, `{-| -}`) are always collected, and
  one in a position where it attaches to nothing (inside an expression, on a
  `where`-bound binding) or a second one on an entity that already has one
  stops the module instead of being discarded silently (GHC-94458 and
  GHC-05641; `PsWarnHaddockInvalidPos`, `PsWarnHaddockIgnoreMulti`). The fix is
  `--` for a comment that was never documentation, or moving the comment to the
  thing it documents.

## Done

- `-Wtabs` landed 2026-12-14 as a39229d096: a tab in code is an error
  with no flag, the reported tabs became spaces up to the next tab stop
  and tabs in comments and strings stay; 907 corpus files, 346 test-root
  files.
- `-Wempty-enumerations` (`[5..1]` is empty) with `-Woverflowed-literals` (a
  literal outside its type's range) as its pair: default-on, tree clean, no
  corpus suppression. Landed 2026-12-14 as b9fe29b3aa: both errors with no
  flag; 70 testsuite sites, none in the corpus.
- `-Wderiving-typeable` landed 2026-12-14 as b20f31c72f: a derived Typeable
  instance is an error with no flag; 242 tree and 3,281 corpus sites,
  clauses, standalone declarations and the imports they alone used,
  rewritten by text.
- `-Widentities` landed 2026-12-15 as 0893cd5f61: a conversion from a
  type to itself is an error with no flag, exempting RULE left-hand sides,
  SPECIALISE calls and generated code; 62 tree, 50 test-root and 294
  corpus sites rewritten by shape, measured by a Hadrian build with the
  flag appended, the sweep and a wrapper-root corpus build.
- `-Wunused-type-patterns` landed 2026-12-15 as b01aaf3675: a type variable
  bound by the patterns of a family instance and unused on the right is an
  error with no flag; 1,792 sites in 470 files took `_`, or `_name` under
  an explicit forall, by `rewrite-utp.rb`; three measurement defects found
  by the runs (one name per position, wrapped names, the bootstrap's blind
  spot for the compiler's own sources).
- The dead-pragma set landed 2026-12-15 as c5da594266: `-Winline-rule-shadowing`,
  `-Wrule-lhs-equalities`, `-Wuseless-specialisations` with its alias,
  `-Wunusable-unpack-pragmas` and `-Wredundant-strictness-flags` are errors
  with no flag; a primop's folding rule does not compete (Prim.Ext's rules
  stay) and the dubious SPECIALISE check (GHC-66582) is deleted, since GHC
  kept that specialisation (#25389); ghc-internal's Arrow and Category
  rules gone; the clean stage-1 rebuild found 39 unused type patterns and
  six bangs a warm measurement root had hidden.
- `MonoLocalBinds` landed 2026-12-15 as c9ed3ec516: hard-coded on, with
  `-Wsimplifiable-class-constraints` and `-Wgadt-mono-local-binds` deleted
  as dead checks; local bindings used at two types or passed to a rank-2
  argument took signatures (tree, 13 accepted tests, about 150 corpus
  files), and a now-monomorphic local turned some `fromIntegral`s into
  identities, dropped; the scan's blind spots (NoMonoLocalBinds pragmas,
  keep-going stopping per package, typecheck.rb's GHC2024 default) cost
  four tier rounds.

## Won't Do

- `-Wmissing-home-modules`: real build hygiene with a near-zero count,
  cheap whenever a batch runs; left as is for now (2026-12-14).
- `-Wdodgy-foreign-imports` is already in `-Wdefault`: nothing to do
  (2026-12-14).
- `-Wredundant-constraints`: the largest dead-code count left (640 tree,
  1,955 corpus sites; 166 tree and 42 corpus files suppress it), but a
  constraint is often deliberate: API stability, `Monad m` where only
  `Applicative` is used, documentation. GHC left it out of `-Wall` for that
  reason, and the removal would rewrite thousands of exported signatures.
- `-Wredundant-bang-patterns`: 926 tree and 4,947 corpus sites, nearly all
  bangs under `Strict`; deleting them ties the code to the extension
  staying on.
- `-Wtype-defaults`: defaulting is a language rule, not dead code; an error
  would demand an annotation on most unannotated numeric literals that
  reach `show` or `^`, a blast radius of OverloadedStrings' order.
