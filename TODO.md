# To Do

## cabal-install from the tree (2026-12-19)

A detour from the GHC API tools item below, at the user's request: the
corpus builds are driven by the nix shell's cabal-install 3.16.1.0, built
by nixpkgs' GHC, while cabal-install is a crucial Haskell package that
should be built by this compiler and used here. doctest 0.25.0.2's option
tests expect cabal-install 3.18's `repl` options.

- Move `libraries/Cabal` (lib:Cabal, Cabal-syntax, cabal-install,
  cabal-install-solver, Cabal-hooks, hooks-exe, cabal-testsuite and the
  rest) from 3.16.1.0 to 3.18.2.0, upstream's change applied over the
  fork's edits; lib:Cabal is a boot library built at stage 0 by GHC 9.14.1
  and at stage 1, so Hadrian, the testsuite and the corpus's tier-2 `cabal`
  project follow.
- Hadrian builds cabal-install into `stage1/bin`, like haddock and hsc2hs.
  Its dependency closure outside `libraries/` comes into the tree as
  libraries (about 25: HTTP, async, atomic-counter, base16-bytestring,
  base64-bytestring, cryptohash-sha256, directory-ospath-streaming, echo,
  ed25519, edit-distance, hackage-security, hashable, network,
  network-uri, open-browser, random, regex-base, regex-posix, resolv,
  safe-exceptions, splitmix, tar, th-compat, unordered-containers, zlib;
  network and resolv are build-type Configure, zlib needs C zlib), stripped
  and made to compile with this compiler.
- The corpus builds (`check.rb`, `add.rb` and the test suites that run
  `cabal` from the PATH) use `stage1/bin/cabal` instead of the nix shell's;
  Hadrian's own build keeps the nix one.
- State, uncommitted (2026-12-19 evening): all three done and the Hadrian
  build passes (`stage1/bin/cabal --version` is 3.18.2.0). The 14 corpus
  packages the global database now provides at the same version (async,
  base16-bytestring, base64-bytestring, edit-distance, hashable, network,
  network-uri, regex-base, regex-posix, safe-exceptions, splitmix,
  th-compat, unordered-containers, zlib) moved from the corpus into
  `libraries/` with their tests, and random 1.3.1 with them (the user's
  choice: test them through libtests wrappers); the cabal project tests
  cabal-install through a `cabal-install-tests` wrapper, its harness runs
  `{cabal}`, the Hadrian-built one, and its freeze is redone for 3.18 (four
  new private copies, os-release fetched by hand during a Hackage outage).
  Left: tier runs 1 to 3 (cabal-testsuite's 440 new fixture files), the
  testsuite, the warnings baseline (the new libraries' -Wall warnings), the
  records (CLAUDE.md, the corpus README, the commit messages).
- State (2026-12-20): the testsuite and tiers 1 to 3 ran
  and their failures are fixed: cabal-testsuite fails only its three
  recorded GHC.Essentials tests; haddock-test, cabal06 (Cabal 3.18 prints
  `--print-ipid` through `notice`, silent under -v0: printed at every
  verbosity again), T4437, pkg_bytecode accepted; doctest needed the
  directories of fastcgi's, magic's and happstack-server-tls's C libraries
  in their registrations (`pkgconfig-depends`); persistent-sqlite's SQLite
  is C11. cabal-install's closure in the compiler's global package
  database cost every compilation about 2 MB of allocation (19 metrics)
  and made cabal's solver prefer it, so Hadrian registers it in a database
  of its own, `stage1/lib/cabal-install.conf.d` (Note [The cabal-install
  package database] in `hadrian/src/Context.hs`), which the corpus tools
  pass to cabal (`--package-db`) and typecheck.rb to ghc; the fixtures
  accepted for the installed hashable and async are upstream's again.
  libdir's size stays +29.9 percent (cabal-install's libraries are
  installed whichever database lists them): `Metric Increase: libdir` in
  the commit. Committed; left: the shake hang (Failing tests).

## Dead code (2026-12-19)

The removals exist to make code dead, and dead code is deleted when it is
certainly dead (the `SpecSig` route, left behind by the multi-signature
SPECIALISE error, was the first case). Three passes, in order, each ending
in a report of what it found and removed, by quantity (names,
constructors, lines, files).

Roots: the compiler's own testsuite does not keep code alive, since its
tests set out to exercise every path and feature; the corpus is the test
of liveness. Every finding is classed as (a) dead even with the testsuite
as roots, or (b) dead only when the testsuite is not a root. Each batch of
deletions is verified by a build and the testsuite (a test whose subject
was deleted goes with it) and the corpus tiers.

- GHC API tools in the corpus, first: every module of the ghc library is
  exposed, so every exported name is GHC API, and the corpus held no user
  of it but weeder (one of Hackage's 183 direct dependents of ghc). Add
  hie-bios, doctest and ghc-tags-core to tier 1 as roots, ported to the
  fork (they link the ghc library, whose extensions, AST and flags the
  fork has changed), with the corpus built and tested before and after,
  and a report of the categories of change they needed. Their uses then
  keep GHC API names alive; pass 1 (committed as 063a525a8a, reverted in
  2560746927 for this) runs again after it. State, committed with the
  cabal-install item (2026-12-20): the "before" tiers ran clean (715,
  1,579, 1,385 s); the three tools and their closure are in tier 1 (19
  packages moved down from tiers 2 and 3); doctest passes under the tree's
  cabal-install 3.18, hie-bios passes since the unused-packages fix,
  ghc-tags-core builds; the "after" tiers ran clean but for the shake
  hang (1,553, 1,870, 1,780 s). Report given 2026-12-20: of 2,008 added
  lines in the nine packages, 1,840 are the import rewrite; the hand edits
  are known shapes of the fork's errors and removed syntax (about 35
  sites), one deleted GHC API constructor (SpecSig, in ghc-tags-core) and
  upstream GHC 10.1's API (about 17 sites, most in ghc-tags-core); the
  manifest's `patched` notes record them per package.
- Done (2026-12-20): the unused-packages error misfired in a multi-unit
  session and wherever a program loads only some of a unit's modules (a
  unit with no modules in the graph, or a file loaded into a unit it does
  not belong to, both in hie-bios). The user's choice: `-Wunused-packages`
  is deleted, the check an error with no flag that judges only a complete
  home unit, whose targets are the ones `ghc --make` or `ghc -M` took from
  the command line (Note [The unused-package check]); GHCi, `ghc -e` and
  GHC API programs are never checked. hie-bios passes all 127 tests and its
  row is `ok`.

## Failing tests (2026-12-16)

Tests that fail now and did not fail on the fork's first test run (taken as
the fork point's state), or whose cause is open. Addressed one at a time,
first; the cabal-testsuite items join its pending repair commit.

- Fixed (2026-12-22): shake's command test hung
  under `check.rb` (no child process, memory growing to the scope's cap)
  from 2026-12-19. Cause, each step measured: `cabal test` gives the test
  a `<pkg>_datadir` variable for every local package of the project, 162
  more in the tier-1 project than in shake's closure alone; shake's `env`
  test passes the whole environment to `process`, whose
  `withCEnvironment` nested one allocation per variable; shake's suite
  links `-with-rtsopts=-K1K`, which 322 variables overflow; and the
  runtime defers a masked thread's stack overflow without growing its
  stack, so the thread livelocks (GHC 9.14.1 too). Not the cause: the
  Hadrian-built hashable, random, splitmix and unordered-containers
  (cabal-built copies hung 3 of 3), cabal 3.18 itself, the environment's
  size in bytes, base's `nubOrdBy`. Fixed in `process` (constant stack
  for the environment and the arguments; test ProcessLargeEnvMasked);
  the upstream reports and the runtime's behaviour are described in
  `UPSTREAM-process-livelock.md`. Verified: testsuite 11,774 expected
  passes, nothing unexpected (540 s); tiers 1 to 3 on a fresh dist 784,
  1,818 and 1,732 s with no unexpected result, shake passing in 32 to
  34 s.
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

Candidates listed 2026-12-17 from the 62 warning flags left, as finders of
redundant or ambiguous code (the unused-code family is done). The flags
on by default leave the tree clean, so their work is the testsuite and the
corpus; a one-pass measurement of the rest, as on 2026-12-03, comes first.

- `-Wunrecognised-modifiers`: a modifier of an unexpected kind
  (`a %True -> a`). On by default.
- `-Wincomplete-export-warnings`: a name deprecated through some export
  paths only. Measure first.
- `-Wunticked-promoted-constructors`: a promoted data constructor written
  without its tick (`Proxy True` for `Proxy 'True`), which names the type
  of the same name when one is in scope. Off by default; measure first.
- `-Wterm-variable-capture`: an implicitly quantified type variable named
  like a term variable in scope, which RequiredTypeArguments reads as the
  term; 137 tree and 1,257 corpus sites on 2026-12-03.
- An underscored binding keeps alive what it uses (2026-12-21): `findUses`
  in GHC.Types.Name.Set treats a binding group with a name beginning with
  `_` as used (b820793f61, 2003), so `_x = f y` keeps `f` and `y` alive at
  the top level and in a `let` or `where`, and one underscore hides a
  whole tree of dead code from the unused-binding errors. The user's guide
  defines a used variable as one exported or in the right-hand side of a
  binding of a used variable, which an underscore only exempts from the
  report. Candidate: keep the exemption for the underscored name, but
  count nothing its right-hand side mentions as used. Not a flag; measure
  the blast radius first (tests, corpus and compiler bindings that keep a
  helper alive this way).

## Done

- Dead-code pass 3, an HIE garbage collector over the compiler, landed
  2026-12-21 (`tools/dead/HieUses.hs`, `garbage.rb`,
  `garbage-delete.rb`): a data constructor that nothing builds, with every
  branch on it, and a record field that nothing reads; a diagnostic never
  raised is such a constructor. Builders outside the source, measured:
  derived `Read`, `Enum` and `Ix` build every constructor, derived
  `Bounded` the first and the last, derived `Data` only `Role`'s (the
  parser's one `fromConstr`), `Generic` none; the exports of `GHC` and of
  the plugin API count as builders and readers, and the four
  `UnknownMessage` hooks stay as API, the user's choices. Deleted in two
  rounds, a third finding none: 142 constructors (4 by hand), 33 fields
  with their writes, 6 declarations the first round left unreachable, the
  module GHC.CmmToAsm.Reg.Graph.Base, and 4 diagnostic codes made
  `Outdated`: 113 files, -1,049 +112 lines. Kept: fields read only by
  derived instances (20) and class (b) (13 constructors), the user's
  choices. Testsuite and tiers clean but for the shake hang.
- Dead-code pass 2, weeder over the compiler, landed 2026-12-21
  (`tools/dead/hie.rb`, `weed.rb`, `weed-delete.rb`). Roots, the user's
  choice: `ghc`'s `main`, the exports of `GHC` and of the plugin API
  (`GHC.Plugins`, `GHC.Tc.Plugin`, `GHC.Driver.Plugins`), every instance,
  and the in-tree and corpus programs that link `ghc`; a text check covers
  weeder's blind spots (`#include`d tables, inactive CPP branches,
  pattern-synonym bodies). Class (a) deleted: 1,034 declarations in two
  rounds (245 in the copied libraries, 9 by hand), which emptied the
  module GHC.CmmToAsm.Reg.Graph.Coalesce: 230 files, -6,900 +375 lines.
  The register tables of the AArch64, RISC-V and LoongArch code
  generators stay whole; class (b), 33 declarations used only by tests,
  stays at the user's choice. Hadrian now computes the unused `happyOutN`
  accessors of the generated parser. Testsuite and tiers clean but for
  the shake hang.
- Dead-code pass 1, the leftovers of the fork's removals, landed again
  2026-12-21 (`tools/dead/leftovers.rb`, `delete.rb`), after the GHC API
  tools joined the corpus. Roots: everything the `GHC` module exports,
  through its `module` re-exports (1,129 names), and the four corpus
  packages that link `ghc`. Class (a) deleted: 49 names (46 values, 3 JS
  pattern synonyms in 2 modules, 57 definitions), with a tuple-bound
  `shallowCoFV` and `shallowCosFV` and five imports they orphaned: 35
  files, -355 +32 lines. Class (b): none (the first run's four are live
  through the `GHC` roots). Testsuite and tiers clean but for the shake
  hang. A text pass cannot see a constructor matched but never built;
  pass 3 is for that.
- `-Wdeprecated-pragmas` landed 2026-12-19 at the user's request, split
  from `-Wunrecognised-modifiers`: a SPECIALISE pragma with several
  comma-separated signatures is a parse error with no flag (GHC-73026).
  The parser was the only producer of the AST's `SpecSig`, which went with
  every case on it and the non-overloaded warning (GHC-35827). Built and
  checked by hand; the testsuite and the tiers were skipped at the user's
  choice.
- `-Wunicode-bidirectional-format-characters` landed 2026-12-18 at the
  user's request, outside the list: an explicit bidirectional formatting
  character anywhere in a source file is an error with no flag, thrown
  before the parse (GHC-03272), and rejected-code.rst lists the nine
  characters. The testsuite gave 11,773 expected passes, 107 expected
  failures and nothing unexpected (529 s), and tiers 1 to 3 on a fresh
  dist took 709 s, 1,579 s and 1,382 s, every known failure failing for
  its recorded reason.
- `-Wnoncanonical-monoid-instances` landed 2026-12-18 as 500185296f and
  `-Wnoncanonical-monad-instances` as f3acfa22fd, both committed untested at
  the user's choice: a noncanonical `mappend`, `return` or `(>>)`, and a
  `(<>)`, `pure` or `(*>)` defined through one, are errors with no flag; the
  fork's `isEtaAliasMG` also catches the eta-expanded backwards forms, which
  loop. Verified the same day on both: the testsuite gave 11,773 expected
  passes, 107 expected failures and nothing unexpected (577 s), and tiers 1
  to 3 on a fresh dist took 710 s, 1,582 s and 1,386 s, every known failure
  failing for its recorded reason.
- The cabal-testsuite hang landed 2026-12-18 as 7a39d6aaa8: GHCi's
  recursive exception handler re-reported a failed write on the same
  broken stderr forever; the harness stops its GHCi servers with SIGINT
  to the process group, which killed the corpus wrapper in between and
  left GHCi's stderr without a reader. GHCi now writes once and exits 1
  (test GhciBrokenStderr; GHC 9.14.1 loops too), and the wrapper execs
  the compiler for `--interactive`.
- Dead-code pruning landed 2026-12-18 (ed5ccc6c6d to 584d015879): what
  an access-time measurement showed nothing builds or tests, in the
  corpus (unbuilt packages, stanzas, examples, documents), the tree (CI,
  release scripts but binary-dist's, transformers' legacy/, Simple
  Setup scripts) and nofib (harnesses, other modes, untested programs),
  then the CPP and cabal conditions, automatic version flags and macros
  no supported compiler or pinned version can take. Verified: clean
  build 1,162 s, testsuite 11,771 expected passes and 107 expected
  failures with cacheprof restored, tiers on a fresh dist 696, 1,535 and
  1,381 s, the known failures each for its recorded reason. The runs
  found files used but not read (opened, globbed, listed, embedded
  while the indexer hid the read): restored, with the rules in the
  commits.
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
- `TypeFamilies` landed 2026-12-16 as 48d570d8c7: hard-coded on, no
  measurement needed since everything it implied was already on; the
  pragma went from 1,892 tree files and 1,254 corpus files, two flag-off
  tests went, and TypeFamilyDependencies stays a flag that implies nothing.
- `GADTs` and `GADTSyntax` landed 2026-12-16 as 15982cccb1, hard-coded on
  with ExistentialQuantification, whose one check GADTs satisfied: the
  names went from 1,256 tree and 755 corpus files, five flag-off tests
  went, five moved to TypeData or RoleAnnotations, and a cabal-testsuite
  fixture whose `other-extensions` field is its point names another one.
- `-Winvalid-haddock` landed 2026-12-17 as 0958611db6: under `-haddock` a
  documentation comment that attaches to nothing, or a second one for an
  entity, is an error with no flag; 41 library and compiler sites (15 of
  them behind Downsweep's pragma) and six of haddock's fixture comments
  became plain, eleven flag tests are compile_fail, and 29 corpus cabal
  files lose the flag.
- `-Wambiguous-fields` and `-Wderiving-defaults` landed 2026-12-17 as
  fe543786ce: an update only its type disambiguates and a deriving clause
  leaving the choice between DeriveAnyClass and GeneralizedNewtypeDeriving
  to GHC are errors with no flag; no tree or corpus site, 13 test sites
  (three run tests rewritten, T5462Yes2 given strategies, T15839a/b
  deleted). Module qualification separates only fields of different
  modules. The history of both went from the compiler and the docs in
  49e9d34559.
- The warning history of every always-on error went from the compiler's
  comments, the users' guide and the test comments on 2026-12-17: the
  former-warnings list and its descriptions left using-warnings.rst for a
  new page, rejected-code.rst, that describes the errors as language rules;
  T12099 (the `-fwarn-` spellings) went, and T13102's orphan package,
  broken since 2026-11-30 behind expect_broken, builds again.
- `-Wname-shadowing` landed 2026-12-17 as aabff40246: a binding that
  shadows a local binding, a top-level definition or an unqualified import
  is an error with no flag (prompt statements at GHCi and derived code
  exempt); about 5,900 tree, 2,300 test-root and 4,000 corpus bindings
  renamed from HIE files (`tools/hie-rename/`), the inner one always.

## Won't Do

- `-Wimplicit-rhs-quantification`: a type synonym whose right-hand side
  quantifies a variable its head does not bind; skipped at the user's
  choice (2026-12-18).
- `-Wview-pattern-signatures`: `f (g -> p :: t)`, which proposal 281
  reparses; skipped at the user's choice (2026-12-18).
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
