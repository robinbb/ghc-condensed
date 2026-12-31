# External package corpus

This directory holds real-world Haskell packages, checked out from
their upstream repositories or unpacked from Hackage, that are built and
tested with the compiler produced by
`hadrian/build`. The GHC testsuite exercises the compiler on small
programs; this corpus checks it against the kind of code people actually
compile with it.

## Running the check

Inside `nix develop`, after a successful `hadrian/build`:

    $ ruby external-packages/check.rb                   # tier 1
    $ ruby external-packages/check.rb --tier 2          # build 1 and 2, test 2
    $ ruby external-packages/check.rb --all             # every tier
    $ ruby external-packages/check.rb --build-root _build-foo

The driver finds `stage1/bin/ghc` under the build root (default
`_build`), hashes the compiler binary together with its package databases
and every library it is installed with, the rts included (`lib/dist.rb`),
and builds into `dist/<hash>/`. A changed compiler or library therefore
always builds from scratch and an unchanged one reuses everything; cabal
cannot tell the two apart on its own because the in-tree version string does
not change between local builds. `--clean` removes the dist directories of
other compilers. Logs land in `dist/<hash>/logs/`, and a machine-readable
summary in `dist/<hash>/results-tierN.json`.

No network is used: the driver passes `--offline`, and every dependency
is either a GHC boot package or part of the corpus. The Hackage index
from `cabal update` must exist, since cabal reads it while solving.

Other options: `--jobs N`, `--only pkg,...` (restrict to some roots),
`--no-tests`, `--no-keep-going`, `--write-project` (regenerate the
`cabal.project` files from the manifest and exit).

## Tiers

| Tier | Contents | Expected duration |
|---|---|---|
| 1 | feature-coverage libraries and light applications | minutes |
| 2 | pandoc, hakyll, sdl2, hledger, happstack and their closures | an hour or more |
| 3 | git-annex and purescript | tier 2 plus about 30 minutes |

`--tier N` builds tiers 1 to N, whose packages tier N's project needs
anyway, and runs the test suites of tier N's roots only, so the three
invocations `--tier 1`, `--tier 2` and `--tier 3` run each suite once (a
lower tier's builds come from the dist the invocation before left); `--all`
tests every tier, and `--only` tests the roots it names whatever their tier.
Each tier has its own generated project file (`cabal.project` for tier 1,
`cabal.project.tierN` otherwise), because cabal solves for every package in
a project at once and the unsolvable packages of a higher tier must not
block a lower one. A standalone project (see the policies) is built after
the tier build, in its own project file and build directory.

## Policies

- **Closed corpus.** Every transitive dependency, test-suite
  dependencies included, is a boot package or a package in this
  directory. The solver is the authority: if `cabal build --dry-run`
wants something from Hackage, it is added here. A package that the
compiler's own global package database already provides at the same
version is never added, nor one of the libraries Hadrian builds for
cabal-install (`stage1/lib/cabal-install.conf.d`, which `check.rb` and
`add.rb` pass to cabal with `--package-db`): cabal gives local packages
the same `-inplace` unit-id suffix that Hadrian gives in-tree ones, so
the two copies would be indistinguishable to cabal's rebuild logic. At a
different version it is fine (the corpus holds Hackage's
haddock-library 1.11.0 for pandoc while the tree ships 1.12.0).
- **Roots and deps.** A *root* is a package chosen for coverage; its
  test suites run. A *dep* is only built. Running a dep's tests would
  pull in its own test dependencies and so on without end. The roots
  are the packages picked for each tier plus, since 2026-11-23, every
  dep in Hackage's top 500 by downloads (yesod excepted) whose test
  dependencies were already in the corpus: 87 packages, three of whose
  test dependencies moved down a tier to be solvable.
- **Tests.** Only cabal `test-suite` stanzas that can be satisfied inside
  the Nix shell are run. Suites that need doctest, hint,
  inspection-testing (GHC-API packages that break on development
  compilers), a display, node, or external tools are skipped, with the
  reason recorded in the manifest. Packages whose tests run through the
  executable instead of a test suite (git-annex) are build-only.
- **Versions.** Each package is pinned at its latest Hackage release that
  Hackage's preferred-versions list does not deprecate (so network-uri is
  2.6.4.2, not the deprecated 2.7.0.0). Clones check out the matching
  git tag. Where a repository hosts several packages, `add.rb --refresh`
  moves it once to the newest tag any of its packages asks for. When no
  tag exists, or the tag's cabal file carries a different version, the
  package is vendored as an unpacked sdist under `vendored/`, as are
  packages whose repositories need nested submodules (digest) or
  generated sources (skylighting), which the sdist carries.
- **Bounds.** `allow-newer: all` relaxes every upper bound: the corpus
  holds exactly one version of each package, so a bound can only accept
  or reject the one plan there is, and the point is to compile the code
  with this compiler, not to validate bounds. Lower bounds still apply.
  A package that genuinely fails against a newer dependency shows up as
  a build failure and is recorded as such.
- **Standalone projects.** A root whose own constraints cannot be met
  inside the single-version corpus gets a cabal project of its own under
  `projects/NAME/`. purescript is one: it pins the happy build tool at
  2.0, which `allow-newer` does not relax, while the corpus holds happy
  2.2. Its manifest entries carry `project: NAME`; `add.rb --freeze
  NAME` records in `projects/NAME/cabal.project.freeze` the exact
  dependency versions that the project's own bounds select, relaxing
  only the bounds on packages the compiler ships, since those versions
  are fixed by the compiler under test; and `add.rb --fetch` vendors
  private copies of them under `projects/NAME/vendored/`. A `constraints:`
  field on an entry adds solver constraints to its project. The private
  copies are built alongside the root but not reported individually.
- **Environment.** A package's `env:` field sets variables for its test
  run, used where the package's own CI selects tests that way (shake
  skips its docs, self and selfmake tests when `CI` is set, as GitHub
  sets it).
- **Test subsets.** A package's `test_runs:` field lists argument
  strings for its test executable; the driver runs `cabal test` once per
  entry and requires all to pass. shake's harness runs one named test
  per invocation and its full suite takes minutes (three of them in
  random testing alone), so shake runs a core subset.
- **No network.** The tests run without network access (decided
  2026-12-16): a test that needs an external site fails whenever the
  site does, which says nothing about this compiler. A package's
  `test_suites:` field names the suites to run when its others need the
  network (http-client runs `spec-nonet`, not `spec`, which fetches
  httpbin.org), and `tests: build` builds a suite without running it
  (http-client-tls, whose suite fetches httpbin.org and badssl.com). To
  check, run the tiers in a network namespace with loopback only, mapped
  back to the caller's uid: `unshare -rn sh -c 'ip link set lo up; exec
  unshare -U --map-user=UID --map-group=GID nix develop --offline
  --command ruby external-packages/check.rb --tier N ...'`; dbus's TCP
  transport tests then fail on getaddrinfo's AI_ADDRCONFIG for
  localhost, which needs a configured non-loopback interface, so add a
  dummy one (`ip link add dummy0 type dummy`, with an address) to tell
  that apart.
- **Flags.** When a package's automatic cabal flag is keyed on a bound
  that `allow-newer` relaxes (path chooses its os-string branch by
  `filepath < 1.5`), the manifest's `flags:` field forces the right
  value in the generated project files.
- **In-tree test suites.** Two standalone projects test code of this
  repository rather than Hackage packages, with the same driver: the
  `libtests` project (tier 1) holds the cabal test suites and benchmarks
  of the in-tree libraries and utilities, which no other harness
  compiles, and the `cabal` project (tier 2) holds the packages of the
  in-tree Cabal repository (Cabal-tests, cabal-testsuite and the rest;
  Cabal and Cabal-syntax come from the compiler, cabal-install from the
  database of its libraries, below, through the `cabal-install-tests`
  wrapper). Their
  manifest entries carry `source: {tree: DIR}`, and `intree.rb` links
  each one at its path; `add.rb --fetch` neither fetches nor strips them
  (the tree is stripped as a whole). A library the compiler ships cannot
  be a local package (see Closed corpus), so `intree.rb` writes a
  wrapper package `<lib>-tests` for it (`source: {tree: DIR, wrapper:
  true}`): the library's cabal file without its library stanza, renamed,
  with build type Simple, in a directory of symbolic links into the
  library. `drop_depends: [PKG, ...]` beside `wrapper` takes packages out
  of its test suites, which is how text's runs without its inspection
  tests. Rerun `intree.rb` after editing one of those cabal files; its
  `--check` mode says whether a wrapper is stale. Benchmarks are built,
  never run, where the entry says `benchmarks: true`, and so is a test
  stanza that is really a benchmark where it says `tests: build`.
  cabal-testsuite's harness is an executable rather than a test suite:
  the entry's `test_exec` field names it and its arguments, and the
  driver runs it with `cabal run` after the build; `env:` values and
  those arguments may name the compiler, the build directories and built
  executables through placeholders (see `lib/manifest.rb`). A dump build
  of a project for the import measurement must start from an empty
  project build directory, since cabal re-runs GHC only where it sees a
  source change.
- **Packages are not modified.** The point is to discover which packages do
  not build or pass with this compiler, so sources stay as released, except
  where the manifest's `patched` field records a deliberate exception
  (hashable, which half the corpus sits on); the edit itself is an
  ordinary commit, since the sources are in the tree. One mechanical
  exception applies to every package: `add.rb --fetch` rewrites the names
  of language extensions this compiler no longer accepts (listed in
  `lib/strip.rb`) in LANGUAGE pragmas, OPTIONS_GHC flags and cabal
  extensions fields, dropping a removed extension, whose behaviour is
  always on, renaming a removed alias such as Rank2Types to the name
  the compiler keeps. It leaves parser test fixtures alone
  (haskell-src-exts's `tests/examples`, listed in `lib/strip.rb`), since
  those are read as data and compared against golden files. A module-wide instance default
  (OverlappingInstances, IncoherentInstances) is dropped like a removed
  extension, and so is NoImplicitPrelude, after the fetch has noted which
  modules had it: those keep their own imports, the others get listed
  Prelude imports (see "Fetching the corpus"); the per-instance pragmas a
  package then needs, found by building it and reading the overlap errors,
  are edited in as a deliberate exception. Packages that do not build or
  whose tests fail are kept, with `expected: build-failure`,
  `test-build-failure`, `test-failure`, `flaky` or `unsolvable` and the
  cause in the manifest. The driver reports them as known and fails only on
  unexpected results, including a known failure that starts passing, so
  that the manifest gets updated. A test suite that does not compile is
  NOBUILD, which only `test-build-failure` covers: `test-failure` and
  `flaky` describe a suite that compiles and then fails, and once covered a
  suite that stopped compiling, which hid three such breaks (2026-12-15).
- **System libraries.** `flake.nix` adds zlib, SDL2, SDL3, OpenSSL, fcgi
  and libmagic to the `glibc` shell for the packages that need them, and
  static musl builds of all but SDL2 to the default one. The static SDL3 has
  only its dummy and offscreen drivers.
- **The two compilers.** With the default compiler, a fully static one,
  `check.rb` links every program fully static too
  (`--enable-executable-static`), and an entry's `static` field replaces its
  `expected` and `reason`, for what musl or a static compiler cannot do.
  `check.rb --build-root _build-lateccs`, in the `glibc` shell, runs the
  tiers with the glibc compiler. Such a run rewrites the tracked
  `cabal.project.tier2` and `cabal.project.tier3` with sdl2, which only that
  compiler builds; `git checkout` restores them.

## Files

- `manifest.yaml`: the single source of truth. One entry per package with
  name, version, path, tier, role, tests, source, expected, and a reason,
  note, flags, env or test_runs field where needed. `index_state` is
  written into
  the project files.
- `cabal.project`, `cabal.project.tier2`, `cabal.project.tier3`:
  generated from the manifest by `check.rb`; committed so that plain
  `cabal` commands work in this directory too. Do not edit by hand.
- `check.rb`: the driver described above. It hands cabal the compiler
  through `dist/<digest>/bin/`, where `lib/ghcbin.rb` writes a `ghc`
  script that execs the compiler and links the other tools beside it,
  and which is first on the test suites' PATH.
  Nothing repairs a generated module: the corpus alex and happy write
  lexers and parsers this compiler accepts as they are (their `Prune`
  modules; happy's `%token.complete` directive for a grammar whose token
  patterns cover the token type), and the wrapper that repaired them is
  gone since 2026-12-22.
  The `Paths_<pkg>` and `PackageInfo_<pkg>` modules need no repair: every
  cabal and custom Setup here links the in-tree Cabal, whose template
  writes `NoOverloadedStrings` and `NoOverloadedLists` instead of
  `NoRebindableSyntax` for a compiler without that extension.
- `add.rb`: adds packages. `lib/hackage.rb` reads the local Hackage
  index (cached in `dist/hackage-index.cache`); `lib/manifest.rb` reads
  and writes the manifest.
- `intree.rb`: links the in-tree packages into their projects and writes
  the wrapper packages (see the policies).
- `vendored/`: unpacked sdists for packages without a git repository.
- `projects/NAME/`: a standalone project's generated `cabal.project`, its
  `cabal.project.freeze`, its clones and its `vendored/` private copies;
  `intree.rb` writes the links and wrappers of `libtests` and `cabal`.
- `upstream.txt`: the origin of every package directory absorbed on
  2026-11-30: the clone's commit and the tags at it, or the sdist and the
  cabal-file revision applied. A directory added later is described by
  its manifest entry and the commit that adds it.

## What is committed

Everything, the package sources included. Until 2026-11-30 the clones and
vendored sdists lived in the working tree only and `add.rb --fetch`
rebuilt them from the manifest, stripping, patching and rewriting each
copy on the way; since then they are ordinary files, absorbed in two
commits so that the fork's deviation from upstream stays readable: first
the pristine sources exactly as fetched (`upstream.txt` records each
directory's origin), then the fork's edits on top (the stripped extension
names, the former patches, the Prelude import rewriting). A later edit to
a package is an ordinary commit, like an edit to an absorbed library, and
a fresh clone of this repository needs no fetch.

Only what the corpus builds and tests is kept (pruned 2026-12-18). In a
copy of the tree whose tracked files had their access times reset, a
clean build, the testsuite and tiers 1 to 3 on a fresh dist ran; the
dist's build directories named the components built, and a file none of
them read went, licences and other platforms' files aside: package
directories nothing builds (72 dependencies no root needed any more,
siblings and examples of multi-package clones, unused vendored copies),
the test-suite, benchmark and executable stanzas never built under the
corpus's flags with the files only they use, unread code and documents
(READMEs and changelogs too, which only a cabal file list names), the
file-list entries left matching nothing, and the CPP and cabal
conditions and automatic version flags no compiler or pinned version at
or above the current ones can take. Three traps of that measurement: a
desktop indexer reads document files when their attributes change, and
under relatime a later real read then leaves no mark (exclude the copy
from indexing; `~/repos` carries a `.trackerignore`); a solved plan
lists every local package, built or not; and a file a library reads at
run time through `getDataFileName` is unread when no test takes that
path, so keep what a cabal file's `data-files` names and the code opens
(jQuery, for shake's reports, criterion's templates and hakyll's example
site went that way and are back since 2026-12-28). Nothing removes a
dependency whose last dependent goes, so check the build directories
after dropping a root. `add.rb --fetch` brings a new package whole;
prune it the same way.

`add.rb --fetch` still materialises what a new manifest entry lacks: it
clones or vendors the missing directories, strips the removed extensions
and gives every module it fetched its Prelude imports: this compiler
never imports the Prelude implicitly, so the modules that relied on the
implicit import get a listed import of the Prelude names they use, found
by building the corpus once with `-ddump-minimal-imports`
(`prelude-imports/README.md`; the build needs `--build-root`, and
`--no-rewrite` skips the step). A module whose dump the build did not
produce keeps a bare `import Prelude` with a marker comment. `--only ROOT`
limits that build to a root that needs every fetched package. The step
ends by turning the lists into `import Prelude` (`whole.rb convert`); a
name of the module's own that then clashes is hidden by hand or with
`whole.rb hide`, as "The whole Prelude" in that README says. The result
is committed with `git add -A external-packages`.

## Adding or bumping a package

Inside `nix develop`, with network access:

    $ ruby external-packages/add.rb --tier 2 --closure PKG...

adds the named packages as roots of the given tier together with every
missing package in their dependency closure, as shallow clones at the
release tags or as vendored sdists. Then run `check.rb
--write-project`, `cabal build --dry-run` for the tier, add whatever the
solver still asks for, and run the check. Record each new failure in
the manifest with a reason. `add.rb --refresh` moves multi-package
repositories forward, `add.rb --replace [--vendor] [--version V] NAME`
swaps a package's source, and `add.rb --remove NAME` drops one. Each
edits the working tree; commit the result like any other change.

A standalone project is added by hand: write its manifest entries with
`project: NAME` and paths under `projects/NAME/`, run `add.rb --fetch`
for the clones, `add.rb --freeze NAME --build-root DIR` for the freeze
file, and `add.rb --fetch` again for the private copies. To re-freeze
after a bump, run `--freeze` again and remove the stale directories
under `projects/NAME/vendored/`. The freeze solves against Hackage's
unstripped cabal files, which name extensions this compiler has
removed in `other-extensions`, so it solves with a wrapper around the
compiler that reports those names as supported; the vendored copies are
stripped before anything is built.
