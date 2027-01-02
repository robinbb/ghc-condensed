# To Do

## Failing tests (2026-12-16)

Tests that fail now and did not fail on the fork's first test run (taken as
the fork point's state), or whose cause is open. Addressed one at a time,
first.

None open.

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
  ghc-internal and every library that uses primops, so off is out of reach;
  on, `x#` is always one token, and code that writes the `#` operator
  against a name (`a#b`) changes meaning. happy writes its pragma into every
  parser (`dropRemovedPragmas` and the corpus happy-lib copies). Counted
  with the token stream on 2026-12-31: no file of the tree or the corpus
  writes `a#b` for the operator. What changes is a name against `#)` or
  `#-}`: 7 lines of scientific, one each of witherable, statistics and unix
  (36 lines in 12 files with the corpus's copies), and in the testsuite
  tcfail206, unboxedsums5 and readFail034, which goes. 1,842 files name the
  extension.

## Optimiser

- Revisit the number of rounds of the simplifier (asked for 2027-01-01).
  Each pass of the simplifier repeats until nothing changes, four rounds at
  most (`-fmax-simplifier-iterations`, `maxSimplIterations = 4` in
  `GHC.Driver.DynFlags`), and then stops without a word; only a compiler
  built with assertions reports "Simplifier bailing out", with the number of
  changes of each round. Seen with the debug compiler at `-O1` in 6 of the
  32 modules of nofib's anna: Parser2 was still making 384 changes in the
  fourth round, StrictAn6 and two others one each. lens, the microlens
  packages and bytestring set 10 themselves, and the test T24582 sets 20.
  In the corpus, 2,459 of 10,369 modules reach the limit, in 4,475 passes.
  The fourth round still makes one or two changes in a third of them, more
  than 100 in 221 and 3,546 in ShellCheck.Parser. No module that sets 10
  reaches it. To measure first, with the limit at 4, at 10 and higher: how
  many modules of the tree reach it, whether more rounds end or go on for
  ever, and what they do to compile time, code size and nofib's allocation.

## Build

- Build for JavaScript (target `javascript-unknown-ghcjs`; GHCJS was the
  separate project whose work GHC 9.6 took in). Nothing has compiled the
  libraries' JavaScript branches since the fork began: 50 files test
  `javascript_HOST_ARCH`, and a missing import, an unused name or an
  incomplete match is an error in each. `compiler/GHC/StgToJS` is compiled
  in every build, but its output is untested. In stages (2026-12-28):

  1. A fourth shell in `flake.nix` with ghc.nix's `crossTarget` set to the
     target and `withEMSDK` on (Emscripten 5.0.6 and Node, from the pinned
     nixpkgs; whether this GHC accepts so recent an Emscripten is not
     known). The `pure-haskell` branches of text and bytestring, which the
     target takes too, are repaired and tested.
  2. The compiler and the libraries built for the target, in a git worktree
     of its own, since configure overwrites the native build's settings;
     repairs until a small program runs under Node.
  3. The testsuite once, to see how much fails: 125 `.T` files have special
     cases for the target.
  4. A decision: keep the backend, and say when this build is repeated, or
     delete it (`StgToJS`, `rts/js`, the `jsbits` of ghc-internal, process
     and unix, the test expectations, text's and bytestring's options).

- The fully static compiler, linked against musl (built 2026-12-28, the
  default since 2026-12-31, root `_build`; README.md, "Nix").
  Stage 0 is on glibc and stage 1 on musl. `ghc`, `cabal` and `haddock` need
  no shared library. From an empty tree on 2026-12-29 it built, its
  testsuite, without the performance tests, had no unexpected failure
  (11,396 passes), and the three corpus tiers no unexpected result. The
  default shell sets `TEST_ENV`, so its performance metrics have references
  of their own. What is left:

  1. A program linked to musl's shared C library, the default, cannot load a
     C object through the rts linker if the object was compiled without
     `-fPIC` and uses a variable of the C library, such as `stdout`: the
     library may be more than 2 GB away. The linker refuses the object with
     its "Recompile with -fPIC" message (2026-12-30; it crashed before). It
     cannot tell the address of a variable, `&environ`, from that of a
     function, so an object that only takes such an address still loads and
     gets a wrong one. Programs that use the GHC API or the ghci library are
     affected; `ghc` and other fully static programs are not.
  2. libdw is left out, so there is no `showStackTrace` and no trace on
     SIGQUIT; that was decided on 2026-12-30. nixpkgs marks elfutils as
     unavailable for a static build. A libdw trace stops at the first
     function without debug information, and our libraries have none, so
     `showStackTrace`, itself library code, shows no Haskell function, and
     SIGQUIT shows only those of a program compiled with `-g`, up to the
     first library function. The other traces work without libdw and give
     the same with both compilers: `HasCallStack`, `-finfo-table-map` and
     cost centres. Only the bootstrap compiler and the stage 0 programs it
     links use libdw.
  3. The corpus was built and tested with it (2026-12-29): every package but
     sdl2 builds, and the rows with a `static` field in `manifest.yaml` say
     what musl cannot do. cabal-testsuite's ForeignLibs fails there too,
     since it builds a shared library. The corpus's programs, 293 of them,
     are linked fully static and need no shared library; linked to musl's
     shared C library, the compiler's default, they gave the same results.
     Cabal links the `Setup` programs of packages that have one to the
     shared C library in either case.
  4. Five more tests marked fragile fail with the static compiler only,
     since they need a shared or a C++ library: ghcilink005,
     load_short_name, plugins-external, T1407 and T20010-ghci.

## Done

- A total match on a pattern synonym defined through nested synonyms of the
  same module is accepted (2027-01-01; Note [Transparent pattern synonyms]
  in GHC.Core.PatSyn, test TransparentPatSyn12). With synonyms nested three
  deep, or two nested ones side by side, as in `pattern P x y <- (A x, B y)`,
  the checker lost the definition and called the match non-exhaustive. The
  fault was the fork's, and an assertion of the debug compiler found it.
- A debug build, to run now and then, never required before a push (first
  run 2027-01-01). The usual runs check neither the compiler's own
  assertions nor, in `ghc` itself, those of the rts. `debug_ghc` links `ghc`
  with the debug rts, `assertions` compiles it with `-DDEBUG`, and `lint`
  passes `-dlint` to the modules that our compiler builds, except the
  corpus's:

  ```
  hadrian/build -j --build-root=_build-debug \
      --flavour=default+late_ccs+fully_static+debug_ghc+assertions+lint
  hadrian/build test -j --build-root=_build-debug --skip-perf \
      --flavour=default+late_ccs+fully_static+debug_ghc+assertions+lint
  ruby external-packages/check.rb --all --no-tests --ghc-options=-dlint \
      --build-root=_build-debug
  ```

  They took 1,267 s, 536 s and 2,125 s, and 8 GB. The build found a
  debug-only function that shadowed its own names (GHC.Data.List.SetOps);
  the testsuite the synonyms above and two tests that only a debug compiler
  runs (T10489, T23142); the corpus nothing. There were lint warnings, of
  INLINE loop breakers and of rubbish literals, but no lint error. An
  assertion that fails shows that two things disagree, not which of them is
  wrong: study both before changing either.
- `--numa` with nursery chunks (`-n`, or `-A16m` and above) no longer stops a
  `-debug` program with a failed assertion (2027-01-01; Note [Borrowed nursery
  chunks] in rts/sm/Storage.c, test NumaBorrow). A capability that has used up
  its node's chunks borrows another node's, which the assertion in
  `assignNurseryToCapability` did not allow; it is now made where each
  capability gets its first chunk after a collection. A second assertion, in
  `resetNurseries`, was right: `allocate` added a block of the capability's
  node to a borrowed chunk, which kept it under `-H` or `-G1`. It takes the
  block from the chunk's node now. Both were upstream's. A program without
  `-debug` only had some slower memory accesses.
- GHCi of a static `ghc` no longer crashes when another thread runs while it
  resets the globals of loaded code (2027-01-01; Note [Reverting CAFs while
  other threads run] in rts/sm/GCAux.c, test RevertCAFs). `revertCAFs`
  walked the list of these globals without the storage manager's lock, and
  then emptied it, so a global added meanwhile was lost and its value freed.
  It stopped cabal-testsuite once in six runs. The code was upstream's. The
  glibc build's `ghc` is dynamic and never puts a global on that list.
- A script whose reader has gone ends like a compiled program under
  `ghc -e`, `ghc --run` and `runghc` (2027-01-01; Note [A script whose reader
  has gone] in GHC.Internal.GHCi.Helpers, test GhcEBrokenPipe): with exit
  code 0 and no message, as in `runghc Prog.hs | head`. They reported a GHC
  bug and ended with 1 wherever the script's stdout was buffered: always with
  a static `ghc`, and since fbb8e6716a with a dynamic one too. GHCi
  gets an exception of the script as text only, so the interpreter's side
  recognises this one. A failed flush on a full disk is reported, with exit
  code 1, where a compiled program says nothing and ends with 0.
- `ghc ... 2>&1 | head -1` no longer hangs (2027-01-01; Note [A build thread
  that dies] in GHC.Driver.MakeAction, test GhcBrokenPipe). A failed write
  killed the thread that ran the build's steps, or under `-j` the one that
  prints, and the main thread waited for ever for what that thread had still
  to do. It hung when a step was left, a second module or a link, or always
  under `-j`. A build that stops because it cannot write its output now ends
  with exit code 1: the flush that came last failed too, and made it 0.
  `ghc --help | head` still ends with 0. GHC 9.14.1 has both faults.
- `import safe` of an Unsafe module is an error in every marked module
  (2027-01-01). In a Trustworthy or Unsafe module it was accepted wherever
  GeneralizedNewtypeDeriving, DerivingVia or TemplateHaskell was on, so
  always under GHC2021 and GHC2024. GHC 9.14.1 has the same fault.
- The Safe Haskell mark of an hs-boot file must be that of its module
  (GHC-51673), and nothing is inferred for an hs-boot file without one, so
  a Safe module cannot import it (2027-01-01). GHC let a Safe module import
  an Unsafe one through its hs-boot file. Four boot files changed their
  mark: two of ghc-internal, and megaparsec's in both copies.
- A module marked Trustworthy that safe inference finds safe is an error
  with no flag, and `-Wtrustworthy-safe` is gone (2026-12-31). 41 modules
  are marked Safe, 7 of ghc-internal and 34 of the corpus with its copies,
  and time-compat whole. A module with RULES is exempt. Win32's Trustworthy
  modules are not measured, since nothing here compiles them.
- Modules import the Prelude whole (2026-12-31), `import Prelude` in place
  of listed imports of names that it exports too: 8,250 files of the tree,
  about 30,700 lines shorter, and 6,352 of the corpus, about 49,600 lines
  shorter. A clash is hidden on the import. "The whole Prelude" in
  `prelude-imports/README.md` has the method. An alex or happy grammar lists
  the exact names that its generated module uses instead (194 files). Left
  with their lists: 1,203 corpus modules whose authors had turned the
  Prelude off, modules with a prelude of their own, and tests about imports.
  The Windows-only modules are converted, but nothing here compiles them.
- A library that reaches `base` only through another package compiles
  (2026-12-31): the lookup of `GHC.Essentials` takes the hidden `base` that
  a visible package or a home unit depends on ((Essentials3) in Note
  [Finding GHC.Essentials]). cabal-testsuite's Indef2, ReexportedModule and
  T11331 pass, which leaves the static compiler ForeignLibs alone. A package
  with no dependency on `base` at all still needs one, as data-default-class
  did.
- The static build is the default (2026-12-31): `nix develop` gives the musl
  shell, and Hadrian's default flavour is static, in the root `_build`. The
  glibc build, in the shell `glibc` and the worktree
  `../ghc-condensed-glibc`, is run on request. What the default gives up:
  shared Haskell libraries, and with them twelve tests of cabal-testsuite,
  all of which test Cabal's support for them; libdw; and SDL2, for which
  sdl3-bindgen-sys stands in tier 3.
- `ghc -e` and `runghc` give a program the buffering that it has when it is
  compiled (2026-12-30; GHC issue #7298). A dynamically linked `ghc` shares
  its `stdout` with the interpreted code and had left it unbuffered.
- The debug information that `-g` writes covers whole procedures again
  (2026-12-30). Since GHC's eebe1658cc (2024) the entries of `.debug_frame`,
  the subprograms and the address ranges had ended after a procedure's
  first block, so neither GDB nor libdw could walk a Haskell stack, and
  debuggers had named a function by that block. The test T14999 covers the
  names as well. It had never run here: the Nix shell had no `gdb`, and
  Hadrian did not tell the testsuite of `gdb` or `readelf`, for which the
  driver now looks itself.
- The output that interpreted code loses with the static compiler is no
  fault (2026-12-30). Its `runghc` and `ghc -e` buffer `stdout` as a compiled
  program does, which T2228 asks for, so a program that leaves through
  `exitImmediately` must flush first. The glibc compiler was the exception
  (GHC issue #7298, repaired since; see above). T-signals-child relied on
  that; it sets line buffering itself now, no longer races with its own
  signal, and its failures count.

- The rts linker on x86-64 ELF (2026-12-30). An object without `-fPIC` that
  reads or writes a variable out of its reach is refused, where the linker
  gave it a jump island to read (test NonPicData). `+RTS -xp` works: it left
  the code of every object in memory that was not executable, so the first
  call crashed (test AlwaysPic).

- text's `simdutf` and `developer` options and bytestring's `pure-haskell`
  work again (2026-12-29); no build here turns them on. The first two
  lacked imports; `developer`'s bounds checks in `Data.Text.Array` used
  names that the unused-matches removal had deleted, and `mapAccumL` had its
  `forall` after the constraint, where it binds nothing in the body;
  bytestring's pure `c_count_ba` took an `Int` for the C one's `CSize`. Each
  library was built with its option on by hand and passed its own tests.

- text's own test suite runs in corpus tier 1 (2026-12-29): its imports are
  repaired, and its wrapper leaves out `tasty-inspection-testing`, which
  does not build here, with the inspection tests that need it
  (`drop_depends` in `manifest.yaml`). 618 tests pass.

- text compiles with its `pure-haskell` option again (2026-12-28), whose
  branches the JavaScript target takes. The import rewriting of 79c010fe1b
  had listed only the names the C branches use: `ArrayUtils` and `Measure`
  lacked Prelude names, and `Data.Text.Encoding` imported three that only
  the C branch needs. No C routine of text is linked with it, and text's 618
  tests pass against it, in a scratch copy with their imports repaired.
- The COMPLETE pragma stays (decided 2026-12-28): a synonym the checker
  cannot see through (a view through a lambda, a partial application or a
  dictionary function that can fail, a string literal) has no other way to
  make a match total without a catch-all. Between 2026-12-24 and 2026-12-28
  the checker came to see through every other synonym, and to report a
  pragma over such synonyms as unnecessary or false; the libraries and the
  compiler then lost their last ones, each set of synonyms being defined
  over one function or over data constructors. The testsuite keeps those
  over opaque synonyms, the tests of the pragma itself, and
  exceptionsrun001's deliberate false claim.
- `base` and file-io open files close-on-exec on POSIX systems too
  (2026-12-28), and `base` duplicates them so, except into descriptors 0, 1
  and 2, which a child expects to inherit (Note [Close-on-exec] in
  `HsBase.h`; tests closeOnExec001 and file-io's CloseOnExec). The only two
  programs of the tree and the corpus that pass a file's descriptor by
  number are tests of that, and clear the flag. A child forked at the wrong
  moment still holds a descriptor until its `exec`. Unchanged: unix's
  `openFd`, whose flags are explicit, and the rts's own files (the event log
  and profiles).
- The same rewrite's 28 names in eight in-tree test modules (2026-12-28).
  Of Cabal-tests' ten unused version-range properties seven run now, one
  with its expectation corrected (`anyVersion` is `>= 0`, no constructor of
  its own) and five with a higher discard limit; three went, which asserted
  that a round trip through the parser normalises a range. IdrisSetup's
  `getVersion`, bytestring's benchmark strings and hpc's four helpers go,
  and os-string's seven sit under the CPP condition of their uses.
- The corpus's export lists no longer carry dead names (2026-12-28). The
  unused-top-binds rewrite (ad1d631b3b, 2026-12-13) had put every dead name
  on its module's list, in 48 library and 19 test modules, which silenced
  the error, kept the dead code and opened abstract types. The dead
  definitions are deleted (`tools/delete-defs.rb`), an unread field of an
  abstract type takes an underscore, and an export stays only where the
  author forgot it (`getProcessConfig`, `ixhamlet`) or nothing else is
  possible (the constructor of persistent's `BackendKey` instances). Among
  the names were a documented law that ran nowhere (quickcheck-classes'
  `eqNegation`) and tests that ran nowhere, in aeson, th-abstraction,
  shakespeare, syb and MissingH: they run now, and aeson's
  `bigNaturalKeyDecoding` had a message that was never right.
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
  inherit, so cabal met "Text file busy"; it wrote them close-on-exec until
  `base` did so itself, and its patch went on 2026-12-28. The remedies
  listed here before were wrong: hie-bios already wrote a temporary file and
  renamed it, which does not help, since the file is busy under any name,
  and it is cabal that starts the script, so hie-bios cannot retry.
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
  17 failures to the three `GHC.Essentials` ones, since repaired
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
