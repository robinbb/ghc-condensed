# prelude-imports

Tooling for the removal of ImplicitPrelude (hard-coded off): every module
that relied on the implicit `import Prelude` gets a listed import of the
Prelude names it uses, from their public home modules, and the names with
no public home from `Prelude` itself. The tool inserts a full preamble,
lets a build with `-ddump-minimal-imports` say which names each module
uses, and replaces the preamble by the trimmed imports.

## Files

- `homes.rb` reads `ghc --show-iface` for `Prelude` and the home modules
  and writes `homes.txt`, one line per Prelude entity (a type, class or
  plain name, or a constructor or method of one) with the modules that
  export the same entity, in priority order. With `--also GHC` the homes
  are intersected with a second compiler's base, so that the bootstrap
  compiler, which builds stage 0 from the same sources, accepts every
  import. Regenerate by hand when base changes:

      nix develop --command ruby prelude-imports/homes.rb \
          --ghc _build-lateccs/stage1/bin/ghc --also ghc

- `homes.txt`: the generated table; checked in.
- `imports.rb`: the tool. `preamble` prints the import block; `analyze`
  classifies sources without writing; `insert` splices the preamble;
  `collect` replaces it by what the dumps justify; `revert` removes it;
  `report` aggregates the JSON files the other commands write.
- `skip.txt`: sources compiled with `-XNoImplicitPrelude` or
  `-XRebindableSyntax` from a test's `all.T` or Makefile rather than from
  a pragma, which the tool must leave alone.
- `rebindable-scan.rb`: the hazard scan for the RebindableSyntax removal:
  definitions, class methods, fixities and unqualified imports of the
  names the syntax resolves through the scope, where the entity is not
  the Prelude's.
- `lib/`: the Haskell header scanner, the source kinds, the dump parser,
  the cabal reader, the dump index and the line formatter.
- `measurements/`: the JSON reports of the measurement runs (untracked).

## The preamble

One listed import per home module, in the priority order of the plan,
`Prelude` last. The priority order is Data.List, Data.Maybe, Data.Either,
Data.Tuple, Data.Bool, Data.Char, Data.Function, Data.Functor,
Control.Monad, Control.Applicative, Data.Foldable, Data.Traversable,
Data.Eq, Data.Ord, Data.Bounded, Data.Enum, Data.Int, Data.Word,
Data.String, Data.Double, Data.Float, Data.Ratio, Data.Semigroup,
Data.Monoid, Text.Read, Text.Show, System.IO. Each entity appears once,
under its first home: GHC attributes a use to the earliest import that
provides it anyway, so listing it again under later homes would only
produce `import M ()` lines in the dumps. Data.Bounded precedes Data.Enum
because Data.Enum re-exports Bounded with a deprecation pragma. The
bootstrap compiler's base (GHC 9.12.2) has no Data.Double and Data.Float,
so those two homes are dropped by the intersection and Double and Float
come from Prelude. `type (~)` is in the Prelude line; the stage 0
compiler gets `-XExplicitNamespaces` for it (hadrian/src/Settings/
Packages.hs and hadrian/cabal.project).

## Which sources are touched

`insert` takes every `.hs`, `.hs-boot`, `.hsig`, `.hsc`, `.lhs` (bird
tracks or `\begin{code}` blocks), `.x` and `.y` (the header block) under
the given directories, except:

- modules with an explicit, non-package-qualified import of Prelude
  outside any preprocessor conditional (one under a conditional serves
  its branch only: every other branch of that conditional gets the
  preamble, an `#else` branch being added when there is none, and a
  branch holding a module header is a stub and stays as it is);
- modules with NoImplicitPrelude or RebindableSyntax in a pragma, or in
  the `default-extensions` of the nearest `.cabal` file;
- files replaced by a preprocessor (`OPTIONS_GHC -F`);
- the sources listed in `skip.txt`.

Left for hand work, and reported: explicit-brace layout, code on the
header's line, a file without a header of its own that `#include`s
another Haskell file (defines only), a file another file `#include`s
without a header of its own (a fragment of that module), and files with
no code (empty, comment-only or parse-error fixtures). An included file
with a header is a template (bytestring's ReadInt, filepath's OsPath
Common): it gets the preamble, and since its dump carries the including
module's name and was compiled without the preamble, `collect` leaves it
the bare import. A file with a header that `#include`s a header-less
fragment gets the preamble after its header, unless the fragment imports
the Prelude itself. A headerless module whose
first code sits under a preprocessor conditional gets it before the
conditional. A module that re-exports `module Prelude` gets the whole
`import Prelude` instead (marked `-- re-exported whole`), which `collect`
leaves alone.

The preamble goes after the header's `where` (after any blank lines that
follow it, with a blank line after the block), once per header when a
preprocessor conditional offers a header per branch, or before the first
code of a headerless module, ahead of any declaration pragma such as
NOINLINE. It takes the indentation of the module body and, in `.lhs`
files, the bird track. A module that refers to Prelude names qualified
(`Prelude.foldr`, `'Prelude.fmap`), and every happy grammar (happy
before 2.1 generates `Prelude.map` and `Prelude.False`), also gets
`import qualified Prelude`, which the implicit import used to provide;
`collect` trims that line from the dump like the others.

## Collecting

After a build with `-ddump-minimal-imports`, GHC has written one
`Module.imports` per compiled module (`.imports-boot` for a boot file),
merging all imports of the same module into one entry. `collect` finds the
dump for each source by the build's layout: `--layout hadrian` looks under
`<build-root>/stage1/<package dir>/build/` (stage 0 when stage 1 never
compiled it); `--layout testsuite` under the `<test>.run` directories kept
by `hadrian/build test --keep-test-files`, taking the directory named after
the source when there is one and otherwise uniting the dumps of that module
in the test directory; `--layout cabal` under the component directories of
`dist/`, choosing the component by `hs-source-dirs` and `main-is`. The dump
entry for each preamble module is filtered to the names the preamble
offered, so the module's own imports of the same module do not leak in; a
preamble line whose module the source already imports whole and unqualified
is dropped as redundant, and so is a name the module imports under its
parent (`IsString(..)` provides `fromString`; GHC credits that import with
the use and reports a line naming the method alone as unused, which fails a
package built with -Werror=unused-imports). Modules without a dump keep the
preamble (`--missing keep`; a supplement block still loses the names the
module's other imports provide, a whole Prelude import's among them), get
`import Prelude` with a marker comment for hand work (`--missing bare`), go
back to their original text (`--missing revert`, for sources the build never
compiles), or, with a homes table, get a reduced block completed to the
whole one (`--missing full`: nothing justifies the reduction, so the next
build judges it; a module without a block gets none). A `Main` takes only
the dump of the component whose `main-is` names it; a source handed to a
preprocessor (`{-# OPTIONS_GHC -F -pgmF ... #-}`) is skipped, since the
compiler reads the preprocessor's output, and so are the sources `skip.txt`
(or `--skip FILE`) lists, as for `insert`: a fixture that compiles but must
keep no import would otherwise get a block from its dump. A dump without an
entry for every home was written by a compile that had no preamble (a
template, or a module rebuilt after collecting) and counts as missing, with
the bare import whatever the mode. `revert` removes the preamble only; a
collected module cannot be put back, so build the dumps once, collect once,
and restore sources from git or `add.rb --fetch` when a redo is needed.

The dump is written by `reportUnusedNames` after type inference, so a
type error or an out-of-scope variable suppresses it; a second pass with
`-fdefer-type-errors -fdefer-out-of-scope-variables -fdefer-typed-holes`
recovers those modules (verified). An out-of-scope type constructor or
class, or a parse error, cannot be deferred: those modules go to hand
work. The deferral also hides a qualified `Prelude.x` the module cannot
see, so the deferred pass is only safe once the qualified line is in
place. A module with CPP gets the dump of the one configuration the
build compiles. `--dry-run` reports what `collect` would write without
writing it.

## The corpus after the removal

Since the ImplicitPrelude removal, `external-packages/add.rb --fetch`
runs the tool over every package it fetched, after the strip and the
patches: `insert` with the repository's `skip.txt` plus the modules the
fetch saw compiled with NoImplicitPrelude or RebindableSyntax (recorded
before the strip removed the pragma or cabal field, since a stripped tree
no longer shows which modules never had the implicit import; the record
is `external-packages/no-implicit-prelude.txt`, which every later pass
over the corpus must honour, as a module that imports what it uses
clashes with the preamble), one corpus build through
`check.rb --all --no-tests --ghc-options=-ddump-minimal-imports`, and
`collect --layout cabal --missing bare` with the dist directory as the
dump root. The block of rebindable names (below) goes in with `insert
--supplement` before the build, skipping only the RebindableSyntax modules
(`external-packages/rebindable-syntax.txt`), and is collected after the
preamble with `collect --homes ... --missing keep`, so that the lines the
preamble kept count as the module's own: the preamble carries Prelude
names alone, and the gated `fromString`, `fromListN` or `fromLabel` would
otherwise be out of scope. A warm dist rebuilds the fetched packages
alone, so the step costs one build of what was fetched. `add.rb --no-rewrite` skips it, and
`audit-patches.rb` disregards import lines when it compares a patched
file with the working copy.

## The rebindable names (phase 2)

With RebindableSyntax always on, a module's literals, `do` blocks, negation
and failable patterns mean whatever `fromInteger`, `fromRational`,
`negate`, `>>=`, `>>`, `fail` and `==` are in scope, and the syntax of
OverloadedStrings, OverloadedLists, OverloadedLabels, OverloadedRecordDot
and MonadComprehensions means the `fromString`, `fromList`, `fromListN`,
`toList`, `fromLabel`, `getField` and `mzip` in scope. (An `if` means the
`ifThenElse` in scope when there is one, which the Prelude exports, and
the built-in conditional otherwise.) `homes-rebindable.txt` lists those
names with their homes, and `homes-rebindable-internal.txt` the same for
ghc-internal's own modules; a `# Gate: MODULE EXTENSION` line marks a home
whose line only modules enabling that extension receive.
`insert --homes TABLE --supplement DIR...` adds the table's lines to every
module, whatever its Prelude imports (NoImplicitPrelude packages included,
modules importing the Prelude whole excepted, since they have the names; a
whole import under a preprocessor conditional does not count, since its
branch may be dead, and a block the live branch makes redundant is reduced
from the dump), and after a build with `-ddump-minimal-imports` under the compiler whose
syntax is rebindable, `collect --homes TABLE ...` reduces each block to the
names the module's syntax used (names its other imports already provide
included), dropping it where nothing was.

## Measurement runs (phase 0)

    ruby prelude-imports/imports.rb insert --json prelude-imports/measurements/insert-tree.json \
        libraries utils ghc linters
    nix develop --command hadrian/build -j --flavour=default+late_ccs --build-root=_build-lateccs \
        "*.*.ghc.hs.opts += -ddump-minimal-imports -Wno-unused-imports"
    ruby prelude-imports/imports.rb insert --json prelude-imports/measurements/insert-testsuite.json testsuite
    TMPDIR=... EXTRA_HC_OPTS="-ddump-minimal-imports -Wno-unused-imports" \
        nix develop --command hadrian/build test -j --flavour=default+late_ccs \
        --build-root=_build-lateccs --skip-test=mostly-static --keep-test-files
    ruby prelude-imports/imports.rb collect --layout hadrian --dumps _build-lateccs/stage1 --dumps _build-lateccs/stage0 \
        --missing revert --json prelude-imports/measurements/collect-tree.json libraries utils ghc linters
    ruby prelude-imports/imports.rb collect --layout testsuite --dumps "$TMPDIR" --json ... testsuite
    ruby external-packages/check.rb --tier N --build-root _build-lateccs \
        --ghc-options "-ddump-minimal-imports -Wno-unused-imports"
    ruby prelude-imports/imports.rb collect --layout cabal --dumps external-packages/dist/<digest> \
        --json ... <manifest paths>
