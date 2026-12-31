GHC-Condensed
============================

For more information, visit [GHC's web site][1].


Building & Installing
=====================

For full information on building GHC, see the [GHC Building Guide][3].
Here follows a summary - if you get into trouble, the Building Guide
has all the answers.

Before building GHC you may need to install some other tools and
libraries.  See, [Setting up your system for building GHC][8].

*NB.* In particular, you need [GHC][1] installed in order to build GHC,
because the compiler is itself written in Haskell.  You also need
[Happy][4], [Alex][5], and [Cabal][9].  For instructions on how
to port GHC to a new platform, see the [GHC Building Guide][3].

For building library documentation, you'll need [Haddock][6].  To build
the compiler documentation, you need [Sphinx](http://www.sphinx-doc.org/)
and Xelatex (only for PDF output).

**Quick start**: GHC is built using the [Hadrian build system](hadrian/README.md).
The following gives you a default build:

    $ ./boot
    $ ./configure
    $ hadrian/build         # can also say '-jX' for X number of jobs

  On Windows, you need an extra repository containing some build tools.
  These can be downloaded for you by configure. This only needs to be done once by running:

    $ ./configure --enable-tarballs-autodownload

  Additionally, on Windows, to run Hadrian you should run `hadrian/build.bat`
  instead of `hadrian/build`.

(NB: **Do you have multiple cores? Be sure to tell that to `hadrian`!** This can
save you hours of build time depending on your system configuration, and is
almost always a win regardless of how many cores you have. As a simple rule,
you should have about N+1 jobs, where `N` is the amount of cores you have.)

The `./boot` step is only necessary if this is a tree checked out
from git.  For source distributions downloaded from [GHC's web site][1],
this step has already been performed.

These steps give you the default build, which includes everything
optimised and built in various ways (eg. profiling libs are built).
It can take a long time.  To customise the build, see the file `HACKING.md`.

## Nix

This repository ships a `flake.nix` that provides a complete build
environment through [ghc.nix][14], the GHC project's own Nix setup: a
bootstrap GHC, `cabal-install`, `alex`, `happy`, the autotools, and the C
libraries GHC links against. You need Nix with the `nix-command` and
`flakes` experimental features enabled. Then:

    $ git submodule update --init --recursive
    $ nix develop                  # enter the build environment
    $ ./boot && configure_ghc      # runs ./configure $CONFIGURE_ARGS
    $ cabal update                 # Hadrian pins a recent index-state
    $ hadrian/build -j             # builds into _build/

`configure_ghc` passes the `--with-gmp-*`, `--with-curses-*`, and similar
flags that point `configure` at the Nix store paths of GHC's C
dependencies. To add flags of your own, append them to `configure_ghc`,
or call `./configure $CONFIGURE_ARGS ...` directly (in zsh, write
`${=CONFIGURE_ARGS}`).

The compiler you built is `_build/stage1/bin/ghc`. Run it from inside the
shell, which supplies the C toolchain it needs for linking. It is fully
static, linked against musl, and so are its programs with `-fully-static`;
without that flag they need musl's shared C library. It cannot build or load
shared Haskell libraries: see "The glibc build" below.

Without `--flavour`, Hadrian uses `default+late_ccs+fully_static`.
`fully_static` makes the compiler and the tools static. `late_ccs` matters
for the testsuite: the plain `default` flavour builds the profiled libraries
without `-fprof-late`, so thirteen profiling tests whose expected output
contains late cost centres from `ghc-internal` fail. The `late_ccs`
transformer adds that flag; the `perf` and `release` flavours include it
too. Hadrian records the flavour in the build root, so later invocations can
omit `--flavour`.

To run the full testsuite:

    $ hadrian/build test -j --summary=_build/testsuite_summary.txt

`--summary` puts the driver's summary file in the build root; without it
hadrian writes `testsuite_summary.txt` into the repository root.

The testsuite finishes with no unexpected failures in this environment, in
about 9 minutes on 28 cores, after a 17-minute build. To run a single test,
pass `--only=NAME`; `hadrian/doc/testsuite.md` lists the other options.

The build log is worth keeping too. Hadrian prints every warning the
compilers emit, and `build-warnings/warnings.rb` extracts them from a
saved log and compares two such lists, so a change can be checked for
new warnings:

    $ hadrian/build -j > build.log 2>&1
    $ ruby build-warnings/warnings.rb \
        compare build-warnings/baseline.txt build.log

`build-warnings/baseline.txt` is the list from the current tree; replace
it with the output of `warnings.rb extract build.log` after a change that
is meant to alter it. The comparison counts warning sites per file, flag
and message, ignoring line numbers, and exits 1 when the log has a
warning the baseline lacks. A change to the compiler rebuilds every
stage-1 package, so that part of the list is complete after any such
change; the stage-0 modules, which the bootstrap compiler builds, appear
only when their own sources changed. Use the log of a plain build: a
`hadrian/build test` run also runs haddock over every package, and its
typecheck-only pass reports selector warnings the build never emits.

An unused package is an error by default in this compiler, so a build with
one fails; a component allowed to warn instead (`-Wwarn=unused-packages`) is
outside the comparison above, since its diagnostic carries no source
location, and is found by reading the log for GHC-42258, whose message names
the home unit.

A second check builds and tests a corpus of real-world Haskell packages
(aeson, lens, pandoc, hledger, and several hundred more, vendored as git
submodules under `external-packages/`) with the compiler you just built:

    $ ruby external-packages/check.rb          # tier 1
    $ ruby external-packages/check.rb --all    # every tier

`external-packages/README.md` explains the tiers, the policies, and how
to add packages.

The default shell is deliberately lean. Two variants add more:

    $ nix develop .#ide            # + haskell-language-server and clangd
    $ nix develop .#docs           # + Sphinx and XeLaTeX for the docs

### The glibc build

A further shell builds a compiler linked against glibc, which can build and
load shared Haskell libraries and has stack traces through libdw. It was the
default until 2026-12-31. Build and test it after a change to dynamic
linking, since the default compiler skips the tests that need a shared
library. Use a worktree of its own, since configure overwrites the settings
of the default build:

    $ git worktree add --detach ../ghc-condensed-glibc
    $ cd ../ghc-condensed-glibc
    $ git submodule update --init --recursive
    $ nix develop .#glibc
    $ ./boot && configure_ghc
    $ hadrian/build -j --flavour=default+late_ccs --build-root=_build-lateccs

The testsuite and the corpus run as above, with the other build root. The
default shell sets `TEST_ENV=musl`, under which the testsuite keeps its
performance metrics apart from the glibc build's.

With [direnv][15], `echo 'use flake' > .envrc && direnv allow` loads the
default shell automatically on entering the directory (`.envrc` and
`.direnv/` are git-ignored). The nixpkgs snapshot (nixos-26.05, which
ghc.nix follows) and the ghc.nix revision are pinned in `flake.lock`, and
`flake.nix` names the bootstrap GHC (`bootghc`, 9.14.1); `nix flake update`
advances the pins. After a bootstrap change, run `./boot && configure_ghc`
again, since `hadrian/cfg/system.config` records the compiler's path.

Filing bugs and feature requests
================================

If you've encountered what you believe is a bug in GHC, or you'd like
to propose a feature request, please let us know! Submit an [issue][10] and we'll be sure to look into it. Remember:
**Filing a bug is the best way to make sure your issue isn't lost over
time**, so please feel free.

If you're an active user of GHC, you may also be interested in joining
the [glasgow-haskell-users][11] mailing list, where developers and
GHC users discuss various topics and hang out.

Hacking & Developing GHC
========================

Once you've filed a bug, maybe you'd like to fix it yourself? That
would be great, and we'd surely love your company! If you're looking
to hack on GHC, check out the guidelines in the `HACKING.md` file in
this directory - they'll get you up to speed quickly.

Governance and Acknowledgements
===============================

GHC is a community project developed by a team of highly-talented
 researchers, individual contributors, and full-time developers. We are indebted to the
[many people](https://gitlab.haskell.org/ghc/ghc-hq/-/blob/main/team.mkd?plain=0#user-content-the-ghc-team)
whose work has brought GHC to its current state.

Some larger decisions are made by a smaller group of core contributors,
as described in our [governance documentation](https://gitlab.haskell.org/ghc/ghc-hq#ghc-governance).


[1]:  http://www.haskell.org/ghc/            "www.haskell.org/ghc/"
[2]:  https://gitlab.haskell.org/ghc/ghc/issues
        "gitlab.haskell.org/ghc/ghc/issues"
[3]:  https://gitlab.haskell.org/ghc/ghc/wikis/building
        "https://gitlab.haskell.org/ghc/ghc/wikis/building"
[4]:  http://www.haskell.org/happy/          "www.haskell.org/happy/"
[5]:  http://www.haskell.org/alex/           "www.haskell.org/alex/"
[6]:  http://www.haskell.org/haddock/        "www.haskell.org/haddock/"
[7]: https://gitlab.haskell.org/ghc/ghc/wikis/building/getting-the-sources#cloning-from-github
        "https://gitlab.haskell.org/ghc/ghc/wikis/building/getting-the-sources#cloning-from-github"
[8]:  https://gitlab.haskell.org/ghc/ghc/wikis/building/preparation
        "https://gitlab.haskell.org/ghc/ghc/wikis/building/preparation"
[9]:  http://www.haskell.org/cabal/          "http://www.haskell.org/cabal/"
[10]: https://gitlab.haskell.org/ghc/ghc/issues
        "https://gitlab.haskell.org/ghc/ghc/issues"
[11]: http://www.haskell.org/pipermail/glasgow-haskell-users/
        "http://www.haskell.org/pipermail/glasgow-haskell-users/"
[12]: https://gitlab.haskell.org/ghc/ghc/wikis/team-ghc
        "https://gitlab.haskell.org/ghc/ghc/wikis/team-ghc"
[13]: https://github.com/ghc-proposals/ghc-proposals
        "https://github.com/ghc-proposals/ghc-proposals"
[14]: https://gitlab.haskell.org/ghc/ghc.nix
        "https://gitlab.haskell.org/ghc/ghc.nix"
[15]: https://direnv.net/                "direnv.net"
