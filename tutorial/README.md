# The tutorial

This directory holds a tutorial on porting Haskell programs from GHC 10 to
ghc-condensed, and the scripts that check its examples and build it into a
static site. `DESIGN.md` records the decisions behind it and the questions
still open; this file says how to write pages and how to build the site.

## Layout

```
pages/          the pages, in pandoc Markdown, each with YAML front matter
  transformations/  the chapters, by kind of rewrite
  flags/        a page per deleted or changed flag, written first by ./stubs
templates/      the HTML page template (ERB) and the highlighting template
assets/         the stylesheet, copied into the site
lib/            the Ruby code that the scripts share
site.yaml       the title, summary, licence line and navigation
codes.yaml      a description of each code on the index of codes
TODO.md         gaps found by test ports, still to fix
stubs           writes stub pages for flags from the fork's records
compiler        builds the fork from the branch's merge base with master
tools           builds the fork's alex and happy into _work/tools/
check           compiles and runs the examples, writes _work/results.json
build           builds the site into _site/
_work/          the examples' files, builds and results (ignored by git)
_site/          the built site (ignored by git)
```

## Building

The compiler is built first, and the tools come from a Nix shell defined in
the repository's flake:

```
tutorial/compiler               # after a rebase, outside the shell
nix develop .#tutorial          # pandoc, Ruby, Pagefind, stock tools
tutorial/stubs                  # after a removal adds a record
tutorial/tools [--fork PATH]    # after the fork or its tools change
tutorial/check [--fork PATH] [--ghc PATH]
tutorial/build
pagefind --site tutorial/_site --serve
```

The fork that judges the examples is always built from this branch's merge
base with `master`, never from the tip of `master`, which moves without this
branch. `compiler` builds it from this tree, whose files outside `tutorial/`
must be the merge base's, into `_build`, and records the commit in
`_build/merge-base.json`. It is the repository's default compiler, fully
static and linked against musl, and the tree must be configured for it
(`compiler` says how when it is not). `compiler` deletes a `stage1` that
was built from other sources first, resumes a build that was interrupted,
and does nothing when its result is up to date. `check` and `tools` refuse
a compiler without that record, of another commit, or rebuilt since by
other means, wherever it comes from, and `build` counts the fork's verdicts
as unchecked once a rebase has moved the merge base.

`check` takes the two compilers from `--ghc` and `--fork`, or from the
environment variables `TUTORIAL_GHC` and `TUTORIAL_FORK`. Without either,
it uses the reference compiler at `../ghc-reference/_build/stage1/bin/ghc`
beside this tree's checkout (see "The reference compiler") and this tree's
`_build/stage1/bin/ghc`, each when it exists. A compiler that is
not found is skipped: it keeps the verdicts recorded for it where the
example has not changed since, and its other verdicts stay unchecked. With
neither compiler, `check` refuses to run. Both compilers link outside the
Nix shell as well. `--only NAME,...` checks some examples only, and keeps
the recorded results of the others.

The examples built with cabal-install (`build=cabal`, below) need two sets
of build tools. The stock set is the cabal-install, alex and happy of the
Nix shell, found on the `PATH`. The fork's set is the cabal-install that
Hadrian builds beside the fork's `ghc`, and the corpus's alex and happy,
which `tools` builds with the fork, offline, into a directory of
`_work/tools/` named by a digest of the fork's `ghc`, its package
database, its cabal-install and the tools' sources; it does nothing when
that directory is complete. `check` takes each tool from an option
(`--cabal`, `--alex`, `--happy`, and `--fork-cabal` and so on), an
environment variable (`TUTORIAL_CABAL`, `TUTORIAL_FORK_ALEX`, ...) or
these defaults; a judge whose tools are missing leaves its verdict
unchecked, and `check` says to run `tools`.

`build` reads `_work/results.json`, so run `check` first: a verdict whose
example has changed since the check counts as unchecked. `build --strict`
fails unless every verdict is checked and passing, and is the build to
publish. Pagefind's search works only over HTTP, hence `--serve`.

## The reference compiler

The reference GHC is GHC built from the fork point, commit `3d326d7d28`,
in a worktree of its own. It was built on 2026-12-20 into
`../ghc-reference/_build` beside this repository's checkout (version
10.1.20261018, `--flavour=default+late_ccs`, 19 minutes 31 seconds on 28
cores), in the repository's Nix shell for glibc, whose bootstrap compiler,
GHC 9.14.1, the fork point accepts. The default shell is for the fork's own
compiler, which is linked against musl:

```
git worktree add --detach ../ghc-reference 3d326d7d28
cd ../ghc-reference                 # then fill the submodules (below)
nix develop <repo>#glibc --command bash -c \
    './boot && ./configure $CONFIGURE_ARGS'
nix develop <repo>#glibc --command bash -c \
    'hadrian/build -j --flavour=default+late_ccs --build-root=_build'
```

The fork point has 33 submodules, which the fork has since absorbed into
its tree. They are plain clones at the commits that the fork point records
(`git ls-tree HEAD PATH`), not submodules registered with
`git submodule init`, since worktrees share `.git/config`. Four commits
(haskeline, directory, filepath, os-string) are on no branch or tag of
their repositories, so a clone lacks them and `git fetch origin SHA` gets
them. containers' nested submodule holds a documentation extension that
the build does not use.

## Pages

A page is a Markdown file under `pages/` in pandoc's dialect, wrapped at 76
columns, with YAML front matter:

| Field     | Meaning                                                                    |
| --------- | -------------------------------------------------------------------------- |
| `title`   | The page's title (required); the page has no `#` heading of its own.       |
| `summary` | One or two sentences, shown in `llms.txt` and the indices.                 |
| `flags`   | The deleted or changed flags that the page treats, by name.                |
| `codes`   | The diagnostic codes that the page treats, as `GHC-nnnnn` or `Cabal-nnnn`. |
| `flag`    | On a flag's page only: the flag that it describes.                         |
| `kind`    | On a flag's page: `extension`, `warning`, `changed-default` or `category`. |
| `status`  | `stub` for a page that still holds only the fork's record.                 |

A page joins the navigation through `site.yaml`; the pages of flags are
listed by the generated `flags/index.md` instead. Link to another page by
its Markdown path (`[Patterns](patterns.md)`): the build turns the link into
one to the HTML page, keeps it in the Markdown copy, and fails on a link to
a page that does not exist.

## Examples

A fenced code block with an `example` attribute is part of an example,
which `check` compiles and the build annotates:

````
```{.haskell example=incomplete-equation variant=before ghc=ok fork=fail:GHC-62161 run=yes}
module Main (main) where
...
```
````

| Attribute         | Meaning                                                                                                                                                                                        |
| ----------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `example`         | The example's name: lower-case words joined by hyphens, unique across the site.                                                                                                                |
| `variant`         | The version of the example, usually `before` or `after` (default `main`).                                                                                                                      |
| `fork`            | ghc-condensed's expected verdict, on every variant: `ok`, `fail`, or `fail:` and the codes that its messages must include (`GHC-nnnnn`, or cabal-install's `Cabal-nnnn`), separated by commas. |
| `ghc`             | GHC's expected verdict, `ok`: on a `before` variant, and only there.                                                                                                                           |
| `staging-options` | The GHC options that stage the example's change, as one shell-quoted string; the same on every block of the example.                                                                           |
| `ghc-staged`      | GHC's expected verdict under the staging options, on any variant; at least one variant of an example with `staging-options` has it.                                                            |
| `file`            | The file that the block belongs to; by default the module's path from its `module` header, or `Main.hs`.                                                                                       |
| `run`             | `yes` to link and run the variant, or `runghc` to interpret its `Main.hs`; every run of an example must print the same output and exit the same way.                                           |
| `ghc-options`     | Options for every compiler that judges the variant, as one shell-quoted string.                                                                                                                |
| `build`           | `cabal` to build the example with cabal-install (default `ghc`, `ghc --make`); the same on every block of the example.                                                                         |
| `tools`           | For `build=cabal`: the set of build tools of the variant, `stock` or `fork` (default `stock` for `before`, `fork` for every other variant).                                                    |

Blocks of one variant with the same `file` are joined in order, so prose
can come between the parts of one module. A block with the class `.hidden`
is checked but not shown, for a module that the example needs and the
reader does not. A variant is compiled with `ghc --make` over its `.hs`
files, and other files are written beside them.

A variant of an example with `build=cabal` is a package: exactly one
`.cabal` file at its top, given with `file=` like every block that is not
a module of its own (an Alex `.x` or Happy `.y` file, `Setup.hs`). `check`
builds it with `cabal build all`, offline, with an empty configuration
that names no package repository, so that only the compiler's own
packages are available, and with the variant's tools; the judge's options
reach the compiler through `--ghc-options`, which applies to the
package's components and not to its setup script. A cabal.project file
of the variant's own is used; otherwise `check` writes one. A run takes
the executable that `cabal list-bin` names, so the package has one. The
messages are shown with the build directory as `dist-newstyle` and with
the response file that cabal-install hands to `ghc` as `<response file>`.
The page names each file above its first block.

To show an example that another page defines, write a fenced div:

```
::: {include=incomplete-equation}
:::
```

## Conventions

- Every example's module imports the Prelude with an item list, naming the
  names that its syntax uses (`fromInteger` for an integer literal), and
  imports nothing that it does not use: ghc-condensed rejects both
  omissions, and GHC accepts the result.
- A `before` variant is a program that GHC accepts, written as a GHC user
  would write it, except for the import list when the example is not about
  imports.
- Only a `before` variant has a GHC verdict. Every other variant is code
  written for ghc-condensed, which alone judges it: do not shape a rewrite
  so that GHC accepts it too, and do not say in the prose what GHC makes
  of it.
- Run every variant that compiles (`run=yes`) whenever the rewrite claims
  to keep the program's behaviour: GHC's build of the `before` variant and
  the fork's build of the `after` variant must then print the same output.
- Name the variants `before` and `after`; `wrong` for a tempting rewrite
  that ghc-condensed rejects too, shown so that it is not made; `changed`
  for a rewrite that ghc-condensed accepts but that changes what the
  program does, in an example of its own, since its run differs; and a
  plain word such as `halfway` for an intermediate step. The caption
  capitalises the name.
- Keep the lines of an example within 76 columns. A long import list
  takes the leading-comma form:

  ```
  import Prelude
    ( IO, Int, Maybe (Just, Nothing), String, error, fromInteger, lookup
    , putStrLn
    )
  ```

- Where a rewrite must supply a case that the program lacks, give the
  program's real answer when it has one, and otherwise an `error` call
  whose message names the function, which does what the failed match did.
- Never write a compiler's message into the prose by hand: the build shows
  the captured message under the example.

## Chapters and sections

`pages/transformations/imports.md` and `patterns.md` are the models. A
chapter opens with a paragraph on the mechanism that it treats and on
when the fork reports it. Each section is titled by the shape of code
that it treats ("Guards", "Lazy patterns") and keeps one order:

1.  What GHC does with that code and what ghc-condensed does, with the
    diagnostic code and the deleted flag, if any.
2.  The `before` variant.
3.  The rewrite, in a sentence or two, and the `after` variant.
4.  The pitfalls, each with a `wrong` variant where the fork rejects the
    tempting rewrite.
5.  "Staging with GHC", a `###` heading: the GHC options that make GHC
    behave as nearly as it can like the fork for this change (`-Werror=`
    for a warning made an error, `-X` for an extension hard-coded on), and
    where GHC's verdict or code under them still differs. The section's
    examples carry those options in `staging-options`, and a `ghc-staged`
    verdict on each variant whose verdict under them the text relies on:
    usually the `before` variant, rejected, and the `after` variant,
    accepted. When GHC has no such option, the part says so.

A table may summarise a section whose rule covers many shapes (the names
that syntax needs), provided that every row has been checked with the
compilers. The page's `flags` and `codes` fields list every flag and
code that its sections treat, `wrong` variants' codes included.

Every code that a page or an example names has an entry in `codes.yaml`,
which the index of codes and `rules.json` show: a description of what the
code reports in ghc-condensed, in one or two sentences, and
`ghc_only: true` for a code that only GHC reports. The file's header
gives the rules. `build --strict` refuses a code without an entry, an
entry for a code that nothing names, and a `ghc_only` mark that the
examples' verdicts contradict.

A flag's page, once written, loses its `status: stub` and has three
sections: "What changed" (what GHC did with the flag and what the fork
does instead), "What to do" (the chapter sections that rewrite its sites,
and the flag's deletion from pragmas and options) with one example
included from its chapter, "Staging with GHC" (the GHC options, which
its `staging` field lists too, and the chapter section that checks them)
and "The fork's record", kept from the stub. A stub proposes its
`staging` options from the fork's record; the written page reviews
them. The generated page `staging.md` collects every flag's options and
the examples that check each, and `check` compiles a module with GHC
under all of them at once, which must succeed without a word.
The pages of `-Wincomplete-patterns`, `-Wincomplete-uni-patterns` and
`-Woverlapping-patterns` are the models; `stubs --force` leaves a written
page alone.
