# To Do

## Failing tests (2026-12-16)

Tests that fail now and did not fail on the fork's first test run (taken as
the fork point's state), or whose cause is open. Addressed one at a time,
first.

- cabal-testsuite, Backpack Indef2 and MultiRepl/ReexportedModule: a library
  without `base` cannot load the implicitly imported `GHC.Essentials`,
  upstream GHC's behaviour since before the fork point; acceptable unless
  fixed upstream.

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

None open.

Extensions, deleted the same way (`DELETED-EXTENSIONS.md`), listed
2026-12-23:

- `MagicHash`: `#` after a name or literal (`x#`, `3#`, `"s"#`), needed by
  ghc-internal and every library that uses primops, so off is out of
  reach; on, `x#` is always one token, and code that writes the `#`
  operator against a name (`a#b`) changes meaning. happy writes its
  pragma into every parser (`dropRemovedPragmas` and the corpus happy-lib
  copies). Measure the adjacent-`#` sites with the token stream first.

The COMPLETE pragma, step 2 (2026-12-24): step 1 made the checker see
through transparent pattern synonyms, extension A let a transparent synonym
provide constraints and its constructors bind dictionaries and GADT
equalities, literals joined the shape, and a pragma all of whose members the
checker sees through is an error, unnecessary or false. Extensions B and C
(2026-12-25) let a synonym and its constructors bind existentials and key a
view through a top-level function by the function, so its pattern may fail;
a pragma whose members cover their type is unnecessary even over views (a
match that needs it to rule out an index, T13717's empty case on `Fin 'Z`,
scrutinises the view's result instead), and one over views through functions
that may fail is believed when the checker cannot show that they cover it.
What is left:

- believed, a view the checker cannot relate to the other members (a
  view through another function, or a constructor): OrdList's `NilOL` and
  `SnocOL`, `Data.Sequence`'s `Empty` with `(:<|)` and with `(:|>)`,
  text's `Empty` with `(:<)` and with `(:>)`, `KindRep`'s
  `KindRepTypeLit` beside its constructors, integer-gmp's `Jp#` and `Jn#`;
- opaque, a view through a lambda: time's `CommonEra` and
  `BeforeCommonEra`;
- the testsuite's pragmas over opaque synonyms, the tests of the pragma
  itself, and exceptionsrun001's deliberate false claim over an opaque
  synonym.

Whether each such pragma is needed was measured on 2026-12-25 by deleting
all 14 outside the testsuite and building the tree, the testsuite and
corpus tiers 1 to 3: eight were needed by a match (Typeable's three, by
binary and lift-type; OrdList's `SnocOL` set, by the compiler's grammar;
both of `Data.Sequence`'s, by megaparsec, mono-traversable, servant and
doclayout; foldl's; strict text's `(:<)` set, by brick). Strict text's
`(:>)` set, lazy text's two, time's and integer-gmp's are used by nothing
built here and stay as public API; OrdList's `ConsOL` set was deleted, and
Typeable's `{App, Con}` and `{App, Con'}` and foldl's `Fold1_` went with
extensions B and C, under which no match needs them.

## Build

- Configure musl for a fully static build: a Nix shell whose C library is
  musl, with static gmp, libffi, numa and libdw (or without the last two),
  and Hadrian's `fully_static` flavour. The `fully-static` test is skipped
  until then, since `have_fully_static_linking` asks for a musl system;
  `mostly-static` covers what glibc allows (2026-12-27).

## Corpus

- Correct the export lists that ad1d631b3b (2026-12-13, unused-top-binds)
  lengthened. Its script put every dead name of a module with an export list
  on that list, which silences the error, keeps the dead code and widens the
  package's interface; nothing imported the names, which were not exported
  before. 48 library modules and 19 test modules are affected, copies not
  counted (2026-12-28, from the export lists before and after the commit).
  The rule instead:

  1. Delete a dead definition, with the imports only it used. This is the
     usual case: the corpus holds only what its build and tests use.
  2. Never open an abstract type. A field or constructor nothing reads goes,
     or the field takes a leading underscore, which the check accepts.
  3. Export only where the author plainly forgot: a `@since` on the name,
     exported siblings, or a module meant for GHCi.

  The modules, by what they probably need, each to be read before the edit:

  - Clearly wrong: colour's Data.Colour.CIE (`cieLuv`, commented out of the
    list by its author, and `u'v'`, under a "not for export" comment).
  - Opened types, once abstract: text-zipper's `TextZipper(..)` (for the
    field `lines_`), brick's `MenuBar(..)`, rere's `CharSet(..)`. To read:
    boxes' `Para` and `ParaContent`, basement's `Winsize`, `NbBytesCont` and
    `NbBytesCont_`, fdo-notify's `ClosedReason` and `NotificationEvent`, the
    `BackendKey(..)` of persistent (Compatible.Types) and persistent-sqlite.
  - Dead helpers, to delete: ChasingBottoms (Approx, ApproxShow,
    ContinuousFunctions, TimeOut's `main`), Diff (DiffContext), crypton and
    cryptonite (P256's foreign imports), basement (Sized.UVect, Sized.Vect,
    Terminal.ANSI), generic-lens-core (Families.Collect), haskell-lexer
    (Lex's `start` states, 130 names), hledger (Commands.Setup),
    hs-crypto-pubkey-types (`private_e`), hs-memory (CompatPrim64),
    isocline, pretty-show (Html), quickcheck-classes-base (Eq's
    `eqNegation`, perhaps a forgotten law), rere (LaTeX), streaming-commons
    (Data.Streaming.Text), ShellCheck (Analytics, CFG, CFGAnalysis,
    Formatter.Diff, Parser), crypto-api (Classes, Modes), text-builder-core
    (two `unsafeUtf16CodeUnits`), happstack-fastcgi, html-conduit
    (TagStream), jmacro (Types), shakespeare (Text.Hamlet).
  - To keep, probably: typed-process's `getProcessConfig` (`@since`),
    persistent's `setRunOnException` and `modifyRunOnException` (siblings
    exported), happstack-lite's eight response functions, ShellCheck.Debug.
  - Case by case: the lenses Template Haskell generates in brick's Forms and
    Widgets.Menu, which cannot be deleted one at a time.

  The test modules are aeson's UnitTests, crypton's CamelliaSpec,
  math-functions' SpecFunctions, missingh's Globtest, Listtest and Timetest,
  persistent's CommentSpec, shakespeare's HamletSpec, nine of syb's,
  th-abstraction's Main and vector-algorithms' Tests. There a dead name may
  be a test its author forgot to run (`t75Test`, `caseTrailingSpaces`,
  `prop_merge`): run it where it passes, and delete only what is no test.
  Every copy of a package gets the same edit (`tools/sync-copies.rb`).
  Correct the recipe in `CLAUDE.md` as well ("a module with an export list
  exports the dead names") and the packages' `patched` notes in
  `manifest.yaml`. Expect two or three build rounds for unused imports, then
  tiers 1 to 3.

## Libraries

- Decide whether `base` should open every file close-on-exec (2026-12-27).
  `openFile` and `openTempFile` pass no `O_CLOEXEC`, so a process started by
  another thread while a file is open inherits the descriptor and keeps it
  for its whole life: a script just written cannot be executed ("Text file
  busy"; hie-bios). Python, Go and Rust set the flag by default. The sites
  are the `std_flags` of `GHC.Internal.IO.FD` and of base's `System.IO`,
  which `openTempFile` uses. It would change behaviour for a
  program that passes a descriptor to a child by number, and `process` needs
  a check: with `UseHandle` on a file whose descriptor already is the
  child's 0, 1 or 2, it skips the `dup2` that would clear the flag. A child
  forked at the wrong moment still holds the descriptor until its `exec`
  (one spawn in 600 in a test that executes the file at once).
  file-io has `openFileWithCloseOnExec` for one file at a time.

## Done

- The corpus dist key covers every library, archive and header the compiler
  is installed with, not only `libHSghc` (2026-12-27, `lib/dist.rb`). An
  rts-only change had left the key alone, so the tiers reused programs with
  the old rts linked in. The other boot libraries had the same gap: a
  function whose unfolding is not exposed can change its body, and a package
  its C code, with the ABI hash unchanged.
- hie-bios's `bios-tests` has a cache directory of its own in the corpus
  run (2026-12-27): its manifest row sets `HIE_BIOS_CACHE_DIR` to a
  directory in the dist. Each run leaves new build directories there, which
  had grown to 9,629 and 14 GB in `~/.cache/hie-bios` in nine days.
- The two causes of hie-bios's flaky tests (2026-12-27). `initLinker_` set
  its done flag before the work and created the linker's lock itself, so a
  second thread went on with no symbol table; `hs_init` creates the lock
  now, the work runs under it and the flag is set last (Note [Initialising
  the linker] in `rts/Linker.c`, test initLinkerConcurrent). And hie-bios
  wrote its wrapper scripts through a descriptor that child processes
  inherit, so cabal met "Text file busy"; it writes them close-on-exec. The
  remedies listed here before were wrong: hie-bios already wrote a temporary
  file and renamed it, which does not help, since the file is busy under any
  name, and it is cabal that starts the script, so hie-bios cannot retry.
  bios-tests then passed 20 runs in 20. That alone shows little, since the
  previous build failed only 1 in 20 the same day, not the 3 in 7 of
  2026-12-23; but its six GHC-session tests crashed 5 times in 221 runs
  before and 0 in 215 after, in simple-bios-shell. If `Compiling re_invalid
  failed` comes back it has another cause: the race was shown to crash and
  to hang, never to print that message.
- zstd is gone (2026-12-27): `-finfo-table-map` data is never compressed,
  so the compiler and the rts no longer link libzstd, `configure` and
  Hadrian have no option for it, and `HAVE_LIBZSTD`, which a stage-0 module
  saw defined twice, is no macro of the tree's. The Nix shell's libdw is
  built without it. `mostly-static` passes over libdw and libelf, as it did
  over libnuma, and need not be skipped.
- `LexicalNegation` and `NegativeLiterals` (2026-12-26), hard-coded on: `-x`
  is a negation, `(- x)` a section, `-5` one literal that calls no `negate`,
  and a negation before an operator tighter than 6 other than `*` and `/` is
  an error, where Haskell 2010 gives another value (`-x ^ 2`).
- A `COMPLETE` pragma whose only view of a function's results leaves some
  unmatched is a false pragma, an error (2026-12-26): master had believed
  `{-# COMPLETE Small #-}` alone, and the match failed at run time.
- Extensions B and C (2026-12-26): a transparent synonym may bind
  existentials, and a view through a top-level function is keyed by the
  function and may fail; a covering pragma is unnecessary over views too, an
  uncovering one over views through functions that may fail believed, and a
  clause after its members redundant; local synonyms reach the checker
  zonked; Typeable's two pragmas and foldl's are gone, and T13717
  scrutinises its view.
- `check.rb --tier N` tests tier N's roots only (2026-12-25), so the three
  tier invocations run each test suite once; `--all` tests every tier.
- th-abstraction's CPP is gone (2026-12-25): its 79 conditionals, in the
  library and the test suite, tested only the template-haskell or GHC
  version and keep the branch this compiler takes, in all four copies.
- The remaining COMPLETE pragmas were measured for need (2026-12-25):
  OrdList's `{NilOL, ConsOL}` was used by nothing and is gone, and
  th-abstraction's shims for template-haskell before 2.21, with their
  pragma, were dead CPP and are gone.
- Synonyms of integral and character literals are transparent
  (2026-12-25): the five literal pragmas, false over their representation,
  went with their representations. Demand's `Card` is a data type of six
  constructors over its bit vectors, `RegClass` a sum of one enumeration
  per register architecture (`Separate` merged into `NoVectors`, which RV64
  and LoongArch were already), and time's month pragma is gone.
- Unnecessary and false COMPLETE pragmas are errors, and extension A
  landed (2026-12-25): a transparent synonym may provide constraints and
  its constructors bind dictionaries and GADT equalities, so `SNat`,
  `SSymbol`, `SChar` and `TypeRep` lost their pragmas; a pragma all of
  whose members are data constructors or transparent synonyms is
  GHC-37316 when they cover their type and GHC-50841 when they do not.
  `IntegerFormat` was dead and is gone, fin drops its `SS'` pragma.
- Transparent pattern synonyms landed 2026-12-24 (step 1 of the COMPLETE
  item): the checker sees through a synonym defined by constructors,
  variables, wildcards, bangs, as-patterns, tuples, lists and views that
  cannot fail, and every COMPLETE pragma that became redundant is gone (39
  in the compiler, 36 in the libraries, 35 in the corpus and its copies,
  20 in the testsuite). Testsuite 11,717 expected passes, nothing
  unexpected; tiers on a fresh dist, every known failure for its recorded
  reason.
- `ImplicitParams` landed 2026-12-24, hard-coded off: `?x` is not syntax
  (binding, occurrence, constraint, Template Haskell constructors), the
  users' guide chapter is gone, and the class IP remains only as
  HasCallStack and HasExceptionContext, any other IP constraint an error
  (GHC-87224). ghc-internal reads a stack with `ip @"callStack"` (a known
  key, solved without a push) and binds one with `withDict`, whose
  evidence is canonical for the class. Testsuite 11,716 expected passes,
  nothing unexpected (415 s); tiers on a fresh dist 775, 1,806 and
  1,753 s, every known failure for its recorded reason.
- `-Wterm-variable-capture` landed 2026-12-23 as 8b26e8b590, in `-Wall`
  only, not as an error (the user's choice): 174 tree sites renamed to a
  primed variable (`tools/rename-tvc.rb`; instance heads and pattern
  signatures by hand), and alex's wrapper template, since alex's tests
  and containers-tests compile with `-Wall -Werror`.
- `NamedFieldPuns` landed 2026-12-23 as 1ea302058d, hard-coded on: a
  field may always be punned, and a binding named like a field never
  counts as shadowing. Verified with the item above: testsuite 11,776
  expected passes, nothing unexpected (571 s); tiers on a fresh dist 785,
  1,827 and 1,757 s, every known failure for its recorded reason. The
  warnings baseline was refreshed after both (dd6ef998ba).
- The underscored-binding rule landed 2026-12-23: a binding group counts
  as used only if one of its names is referenced, so an unreferenced `_x`
  is still never reported but no longer keeps alive what it mentions
  (`findUses` in GHC.Types.Name.Set; GHC counted any group with an
  underscored name as used), whatever its strictness, and the error names
  the unused underscored binding that mentions the reported name. Measured
  first with a compiler that logged what the rule would lose: nothing in
  the tree, the testsuite or nofib, 9 names in 3 corpus places, fixed:
  hspec-core's `_ignoreUnusedWarning` and the function only it used,
  lens's hunit `Shape`, whose constructors only its `makePrisms` prisms
  mentioned (no exemption for spliced names, the user's choice), and
  hashable's instance checks, which now mention only `hash`. Tests
  UnderscoreUses1 to 3. Testsuite 11,777 expected passes, nothing
  unexpected (542 s); tiers on a fresh dist 782, 1,837 and 1,774 s, every
  known failure for its recorded reason.
- The shake hang landed 2026-12-22 as 740c575a94. shake's command test
  hung from 2026-12-19: its `env` test passes the whole environment, which
  `cabal test` fills with a `<pkg>_datadir` per local package, to
  `process`, whose nested allocation per variable overflowed the suite's
  `-K1K` stack inside a mask, where the runtime defers the overflow and
  the thread livelocks (GHC 9.14.1 too). `process` now builds the
  environment and argument arrays in constant stack (test
  ProcessLargeEnvMasked); `UPSTREAM-process-livelock.md` describes the
  fixes and reports upstream would need. Testsuite 11,774 expected passes,
  nothing unexpected (540 s); tiers on a fresh dist 784, 1,818 and
  1,732 s.
- The unused-packages check landed 2026-12-20 as dccc5b61ae:
  `-Wunused-packages` is deleted, and the check, an error with no flag,
  judges only a complete home unit, whose targets `ghc --make` or `ghc -M`
  took from the command line (Note [The unused-package check]); it had
  misfired in hie-bios's multi-unit and partial sessions. GHCi, `ghc -e`
  and GHC API programs are never checked; hie-bios passes its 127 tests.
- cabal-install from the tree landed 2026-12-20 as 2e13cb128a, with the
  GHC API tools. `libraries/Cabal` moved from 3.16.1.0 to 3.18.2.0;
  Hadrian builds cabal-install into `stage1/bin`, its closure in-tree
  libraries registered in a database of their own,
  `stage1/lib/cabal-install.conf.d` (Note [The cabal-install package
  database]), since in the global one they cost every compilation about
  2 MB of allocation; the corpus builds with that cabal. 14 corpus
  packages and random moved into `libraries/`, tested through libtests
  wrappers; libdir grew 29.9 percent (`Metric Increase: libdir`).
  hie-bios, doctest and ghc-tags-core joined tier 1 as roots, so that
  their GHC API uses keep names alive for the dead-code passes: of their
  2,008 added lines 1,840 are the import rewrite, and the manifest
  records the rest (c122ff3535).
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
- The dead-code passes were listed 2026-12-19 (07f0533607): code the
  removals make dead is deleted when it is certainly dead. The corpus is
  the test of liveness, not the compiler's testsuite, which sets out to
  exercise every path; each finding is class (a), dead even with the
  testsuite as roots, or (b), dead only without it, and each batch is
  verified by a build, the testsuite and the tiers.
- The failing tests listed 2026-12-16 were repaired that day
  (be7bf5b5e7, d714436686, 2070496623, 391e77e495): cabal-testsuite from
  17 failures to the three `GHC.Essentials` ones under Failing tests
  (SetupHooks goldens, `mfix` for `mdo`, clones of ekmett/void for
  repositories whose cabal files name removed extensions), T5634 by the
  loader fix, bytestring's lazy `breakEnd`, binary's prim TyCon
  fingerprints, pandoc's org fixtures restored from the import pass; the
  tests that need an external site went or are not run (9fb2608738). The
  other expected-failure rows fail for reasons outside the compiler:
  clock's `properFraction`, attoparsec's t_iter against text 2.1.4,
  haddock-library's four upstream fixtures, th-compat's abstract Q,
  pandoc's two citeproc tests, the three unsolvable rows.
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

- `-Wunrecognised-modifiers`, `-Wincomplete-export-warnings` and
  `-Wunticked-promoted-constructors` stay warnings, the user's choice
  (2026-12-23), after a measurement stopped before the corpus build
  finished. Unrecognised modifiers: none in the tree, 48 in the test
  roots, all in the modifier tests themselves (Modifiers,
  ModifiersSuggestLinear, Modifier1Linear, T18888); as an error every
  modifier but a multiplicity would be rejected, declaration modifiers
  included. Incomplete export warnings: 2 in the tree, base's GHC.Num,
  whose types `Integer` and `Natural` are exported undeprecated beside
  their deprecated constructors by design; 2 in the test roots, the
  flag's test ExportWarnings6 and ExportWarnings_base, a helper of
  ExportWarnings1 to 5. Unticked promoted constructors: 3,480 in 426
  test-root files (T8095 1,004). The corpus showed none of the first
  two in tier 3's packages.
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
