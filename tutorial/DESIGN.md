# Design of the tutorial

The tutorial teaches readers, above all agents, how to rewrite a Haskell
program that GHC 10 and its tools (Cabal, Alex, Happy) accept so that
ghc-condensed accepts it too. It aims to visit every kind of change that
the fork calls for at least once, with examples, explained. This file
records the decisions taken since 2026-12-20 and their reasons.

## Decisions

1.  **Source format: pandoc Markdown.** Agents will draft most pages, and
    they write Markdown more reliably than AsciiDoc or reStructuredText.
    pandoc's dialect gives fenced code blocks named attributes
    (`{.haskell example=... fork=...}`), which plain CommonMark lacks.
    AsciiDoc with Asciidoctor was the close alternative (first-class block
    attributes, Ruby extensions in the renderer's own process, callouts);
    Markdown won on the agents' fluency and on the Markdown copies of the
    pages, which Asciidoctor cannot write.

2.  **Generator: Ruby scripts over pandoc.** `build` parses each page once
    with pandoc into its AST, annotates the examples, and writes the HTML
    page, its Markdown copy and the files for agents from that one parse.
    Pagefind adds search. mdBook (the Rust Edition Guide's tool, the
    closest precedent) passes a block's info string through unparsed, and
    its Markdown parser differs from the extractor's; Sphinx with MyST and
    MkDocs bring a Python toolchain; Antora's extensions must be
    JavaScript. Hakyll compiled by ghc-condensed (the corpus builds it) can
    replace the Ruby driver later without touching a page.

3.  **Examples are checked in place.** The code lives in the pages, as
    literate code does; `check` extracts it, compiles each `before` variant
    with both compilers and every other variant with ghc-condensed alone,
    compares the outcome with the page's expected verdicts, and records the
    messages and the output. A port targets the fork: the rewritten code is
    not meant to compile with GHC, which rejects, for one, a type family
    whose module has lost its `TypeFamilies` pragma (decided 2026-12-21).
    The approach follows the TypeScript handbook's checked samples and
    Scala's mdoc, whose failing blocks carry their expected errors. A plain
    literate Haskell file cannot serve: it is one module, and a page holds
    many programs, some of which must fail.

4.  **The reference compiler is the fork point.** "GHC 10" means GHC built
    from commit `3d326d7d28`, the fork point (in-tree version 10.1): it is
    the baseline against which every deletion was measured, and nixpkgs
    has no GHC 10. It was first built on 2026-12-20 (README.md, "The
    reference compiler").

5.  **Captured messages are shown.** Under each failing example the page
    shows the fork's message as the check captured it, so that the text on
    the page is the text that a reader will meet.

6.  **Runs are compared.** Where a rewrite claims to keep the program's
    behaviour, both variants are run, and the check requires the same
    output and exit status.

7.  **Two organisations, examples defined once.** Chapters by kind of
    rewrite carry the examples; a page per deleted or changed flag says
    what changed and links to the chapters. An example is defined once, on
    the page where it fits best, and shown elsewhere by an `include` div.
    The flags' pages start as stubs generated from `DELETED-EXTENSIONS.md`
    and `DELETED-WARNINGS.md` and are then rewritten by hand.

8.  **Outputs for agents.** Every page has a Markdown copy at the same
    path; `llms.txt` lists the pages, `llms-full.txt` holds them all, and
    `rules.json` maps each diagnostic code and flag to the pages and
    examples that treat it, with each example's files and verdicts, and
    gives each code's description from `codes.yaml`.

9.  **Where it lives.** The tutorial is developed on the `tutorial` branch
    until the checker works with both compilers, then merged into
    `master`, after which each removal commit updates the tutorial as it
    updates `DELETED-EXTENSIONS.md` (a rule to add to `CLAUDE.md` then).
    Each page's footer names the commit that it was built from and the
    compilers that checked it.

10. **Licence.** The text and the examples are licensed under CC BY 4.0
    (`LICENSE.md`). The scripts, templates and stylesheet are software, for
    which CC licences are not meant, and fall under the repository's
    licence.

11. **Chapters by concept, flag names in an appendix.** The chapters are
    organised by concept and written in the order of "Writing order"
    below (decided 2026-12-21). What is only the name of a flag (a
    deleted extension named in a `LANGUAGE` pragma, a deleted warning
    flag or a `-fwarn-` spelling, an unrecognised or misplaced pragma) is
    treated in an appendix, "Pragmas and options", beside the flags'
    pages, although a porter meets those errors first: such a chapter
    would touch most concepts without ordering them.

12. **A port is staged with GHC.** Every section says which GHC options
    make GHC behave as nearly as it can like the fork for its change
    (`-Werror=` for a warning made an error, `-X` for an extension
    hard-coded on), and its examples check GHC's verdicts under them. A
    porter compiles the original code with all of them first and fixes
    what GHC reports while the code still builds with GHC, then moves to
    ghc-condensed for what GHC cannot approximate ("The porting loop";
    decided 2026-12-21). The options are shown as command-line flags
    only. Each flag page lists its options in a `staging` field, and
    the generated page `staging.md` collects them.

13. **The fork is built from the merge base** (decided 2026-12-28). The
    examples are judged by ghc-condensed as this branch's merge base with
    `master` has it, never by the tip of `master`, so that the pages, the
    records that they cite and the verdicts describe one state of the
    fork. `compiler` builds it and records the commit, and the other
    scripts refuse any other compiler (README.md, "Building"). A change on
    `master` reaches the tutorial by a rebase. Since `master` made the
    fully static compiler its default (2026-12-31), that is the one built.
    The reference GHC stays on glibc, as GHC's users have it, so the
    examples also show what differs because of the C library.

## Writing order

The chapters come roughly in the order in which a porter meets the
errors, since a module stops at the first phase that fails (lexer,
renamer, typechecker, pattern-match checker), and within a phase the
changes that the corpus meets most often come first. A phase may add
sections to a chapter that an earlier phase began. Every section ends
with its staging part (decision 12), written with the section, never
after it. The implicit Prelude is left out for now (see "Open
questions").

0.  **Style.** Imports and exports and Patterns are finished first, as the
    model chapters that agents will imitate, with a Guide page on the
    porting loop: compile, read the diagnostic code, find its page,
    rewrite, compile again.

1.  **What most programs meet.**
    - Source text: tabs.
    - Imports and exports: the names that literals, `do` and negation
      need; unused and dodgy imports; dodgy and duplicate exports; the
      `pattern` namespace.
    - Library changes: `head`, `tail`, `init` and `last`.
    - A worked port in the Guide: one small program, from its first error
      to a clean build.

2.  **The renamer, mostly** (unused top-level definitions are found after
    typechecking).
    - Names and bindings: shadowing, unused pattern variables, unused
      top-level definitions, unused local bindings, unused `forall`
      binders, unused type patterns, record wildcards that bind nothing,
      pattern bindings that bind no variable.

3.  **The typechecker.**
    - `do` notation: discarded results.
    - Classes and instances: derived `Typeable`, missing methods,
      non-canonical instances, deriving without a strategy.
    - Types and signatures: local signatures under MonoLocalBinds, type
      variables that ScopedTypeVariables brings into scope, bindings that
      generalise without the monomorphism restriction, identity
      conversions, deep subsumption, `Type` for `*`, kind signatures where
      CUSKs served, kinds that PolyKinds generalises, impredicative types.
    - Records: missing fields, updates that only a type disambiguates.

4.  **The pattern-match checker.**
    - Patterns: redundant matches, inaccessible code and the model limit,
      beside incomplete matches.
    - Records: selectors and updates that may fail.

5.  **Removed syntax and rare errors.**
    - Source text: layout without NondecreasingIndentation, bidirectional
      formatting characters.
    - `do` notation: ApplicativeDo, RecursiveDo, QualifiedDo.
    - Patterns: n+k patterns.
    - Syntax and literals: Arrows, datatype contexts, NumDecimals,
      QualifiedStrings, MultilineStrings, overflowed literals, empty
      enumerations, operators with a space on one side.
    - Imports and exports: level imports.
    - Classes and instances: overlapping and incoherent instances.
    - Optimisation pragmas: rules, SPECIALISE pragmas (useless ones, and
      those with several types) and UNPACK pragmas, strictness flags on
      unlifted fields.

6.  **Build tools**, once the checker builds more than `ghc --make` (see
    "Proposal for phase 6" and its "Outcome"): Cabal package
    descriptions, Alex lexers, Happy grammars.

7.  **The appendix**, "Pragmas and options": deleted extension names in
    `LANGUAGE` pragmas, old names, deleted warning flags and the `-fwarn-`
    spellings, unrecognised and misplaced pragmas, documentation comments
    that attach to nothing, and options whose default changed.

The flags' pages are not scheduled apart: a chapter counts as done only
when no flag page that it covers is still a stub. Of the 62 extensions, 45
were hard-coded on or were no-ops, and for most of them the rewrite is the
pragma's deletion, so their pages are drafted in batches from one model
page; the exceptions, which change a program's meaning and get a full page
with their chapter, are RebindableSyntax, MonoLocalBinds,
ScopedTypeVariables, DuplicateRecordFields, MultilineStrings,
ImpredicativeTypes, PolyKinds and ExplicitNamespaces.

The frequencies are the corpus's, which leans towards libraries; a port of
a few ordinary applications would show whether their errors rank alike.

## Proposal for phase 6

Proposed on 2026-12-21; its three decisions were taken the same day (see
"Decisions"), and the generator fixes that the first one asked for were
made on master on 2026-12-22. Phase 6 needs examples that cabal-install
builds, running Alex and Happy, while `check` builds with `ghc --make`
alone.

### What the probes showed

Two packages were built on 2026-12-21 with the Nix shell's tools
(cabal-install 3.16.1.0, alex 3.5.4.2 and happy 2.1.7, none patched),
offline, from a project file whose `active-repositories` is `:none`, and
with a `CABAL_DIR` of their own:

- cabal-install builds without a package index, and accepts both
  compilers. It warns about the missing index and about compiler
  versions that it does not know, but these warnings do not stop it.
- A package whose executable lists `Paths_demo` builds with GHC, and fails
  with the fork. cabal-install writes `{-# LANGUAGE NoRebindableSyntax
  #-}` into that module, and the fork rejects the name (GHC-46537). The
  in-tree Cabal (3.18.2.0) writes `NoOverloadedStrings` and
  `NoOverloadedLists` instead for a compiler that lacks the extension, and
  a package with both modules compiles when the cabal-install that
  Hadrian builds from it drives the build (master's 0860459926).
- A package with an Alex lexer (the `basic` wrapper) and a Happy grammar
  builds with GHC. With the fork, the generated lexer fails on four
  `-fno-warn-` options in its `OPTIONS_GHC` pragmas (GHC-04924), and the
  generated parser on `TypeSynonymInstances` in its `LANGUAGE` pragma
  (GHC-46537). Both errors stop the modules at their headers, so the
  fork has not judged the generated code itself yet.

In the last two cases the porter's sources are not at fault: a tool wrote
the code that fails. A port must therefore change tools as well as
sources, and the tutorial must say which tools to use.

### What the chapters would treat

The items come from the fork's records (`DELETED-EXTENSIONS.md`,
`DELETED-WARNINGS.md`, the `patched` notes of the corpus manifest and the
repository's `CLAUDE.md`). As in the other chapters, each one is checked
with an example before it is written.

- **Package descriptions.**
  - Deleted extension names in `default-extensions` and
    `other-extensions`.
  - Deleted warning flags and `-fwarn-` spellings in `ghc-options`.
  - An unused `build-depends` entry. It is an error with no flag
    (GHC-42258) for a home unit whose targets came from the command
    line, which every cabal component is. Three cases are hard: a
    dependency used only through its `MIN_VERSION_` macros, one in a
    `common` stanza that a component does not import, and one kept for
    `reexported-modules`.
  - A custom `Setup.hs` whose `setup-depends` names more than it
    imports.
  - A component without `default-language`, which Cabal compiles as
    Haskell98.
  - The `Paths_` and `PackageInfo_` modules.

- **Alex lexers.**
  - The pragmas that alex writes.
  - The template's imports that a lexer leaves unused.
  - The template's `fromIntegral`, an identity conversion when
    `alexGetByte` yields `Int`.
  - The code of the `.x` file itself. It meets every rule of the earlier
    chapters, and its errors are reported at the grammar's lines through
    `LINE` pragmas.

- **Happy grammars.**
  - The `LANGUAGE` pragmas that happy injects.
  - A token's payload matched by a one-alternative `case`, which is a
    match that can fail.
  - The wildcard token alternative, which is redundant when the
    grammar's tokens cover every constructor.
  - Template bindings and reduction binders left unused.
  - The grammar's own code, such as `head` and `tail`, or shadowing in
    `>>= \ $1 ->`.

### Changes to `check`

1. **A `build=cabal` attribute**, the same on every block of an example
   (default `ghc`). A variant of such an example has exactly one `.cabal`
   file, given by `file=`. It is built by `cabal build` in its own
   directory, with these settings:
   - `--offline`;
   - `--with-compiler` and `--with-hc-pkg` for the judge's compiler;
   - a `--builddir` for each judge;
   - a `CABAL_DIR` that belongs to `check`, under `_work`;
   - a `cabal.project` that `check` writes (`packages: .` and
     `active-repositories: :none`), unless the variant has its own.

   Dependencies are limited to the compilers' boot packages. This keeps
   the build offline and the store empty.

2. **A `tools` attribute on each variant**, `stock` or `fork`:
   - `stock` means the cabal-install, alex and happy of the Nix shell;
   - `fork` means the tools that the fork prescribes ("Decisions",
     item 1).

   The default is `stock` for `before` and `fork` for every other
   variant. A `halfway` variant with `tools=fork` and the original
   sources therefore isolates the change of tools from the changes to the
   sources. `check` finds the tools as it finds the compilers: from
   options (`--cabal`, `--alex`, `--happy`, and the same with `fork-`),
   then environment variables, then defaults. A judge whose tools are
   missing is `unchecked`, not failed. The tools' versions go into
   `results.json`, and the footer names them beside the compilers.

3. **Options.** `ghc-options` and `staging-options` reach the compiler
   through cabal's `--ghc-options`, which applies to local packages
   only. All three judges therefore build the same package.

4. **Verdicts.** Codes are read as they are now. In addition, `Cabal-nnnn`
   codes may appear in `fail:` lists, beside `GHC-nnnnn`, for the errors
   that cabal-install reports itself; the probe's failed build ended
   with one, Cabal-7125. Whether a deleted name in `other-extensions` or
   `ghc-options` has a code of its own is not yet checked.

5. **Runs.** `cabal list-bin` names the executable, which `check` then
   runs as it does now. A package with several executables names the
   one to run with `run=NAME`.

6. **Paths in messages.** A message about a generated module names its
   path under the build directory, which is `check`'s own directory. The
   page shows the path from the component's `build/` or `autogen/`
   directory onwards.

### Decisions

1. **A port uses the fork's tools** (decided 2026-12-21): the corpus's
   patched alex 3.5.4.2 and happy 2.2 (with happy-lib), and the
   cabal-install 3.18.2.0 that Hadrian builds from the in-tree Cabal into
   `stage1/bin`. Since 2026-12-22 the two generators write lexers and
   parsers that the fork accepts as they are (master's bcdc0b0cfb and
   f934e515ad):
   - a `Prune` module in each keeps only the template code and the
     imports that the grammar's code reaches;
   - happy's new `%token.complete` directive says that the grammar's
     `%token` patterns cover the token type, and happy then writes no
     catch-all alternative for it.

   The corpus's wrapper around `ghc`, which had repaired the generated
   modules after a failed compilation, is gone (3f72425ec1):
   `external-packages/lib/ghcbin.rb` now writes a `ghc` script that only
   execs the compiler. Hadrian still repairs the compiler's own lexers
   and parsers, which it generates with the Nix shell's stock alex and
   happy, in `hadrian/src/Rules/Generate.hs` (`dropRemovedPragmas`,
   `dropUnusedTemplateImports`, `tokenCasesCatchAll`,
   `wildcardUnusedBinders`, `dropUnusedTemplateBindings`); a reader's
   build does not go through Hadrian.

2. **A script builds the fork's tools for `check`** (decided
   2026-12-21). A new script, `tutorial/tools`, builds alex and happy
   once with the fork, offline, from the corpus's sources and in a project
   of its own, into `_work/tools/<digest>`, where `check` finds them. The
   fork's cabal-install needs no such step: it is in the compiler's
   `bin` directory. `check` itself never builds tools.

3. **Readers have the fork's tools** (decided 2026-12-21). The chapters
   assume that a reader has the fork's cabal-install, alex and happy, as
   they have its compiler. The fork ships no binaries yet, but it will;
   until then a reader builds the tools from the fork's sources, as they
   build its compiler.

### Order of work

1. The generator fixes, so that the output of alex and happy needs no
   repair. Done on master on 2026-12-22 ("Decisions", item 1); the
   corpus's test suites of alex and happy pass without the wrapper.
2. `check` and `tools` as above, and the "Examples" section of
   `README.md` with its table. The first check of `tools` is the probe
   package, built with the fork's tools and the fork's `ghc`.
3. The three chapters, each with its staging part: `-Werror=` options in
   `ghc-options`, and `-Werror=deprecated-flags` for old names. The
   appendix found that no GHC option rejects a `-fno-warn-` spelling, so
   GHC probably cannot stage a change of generators.
4. A seventh worked port: a small package with a lexer and a parser,
   taken from the stock tools to a clean build.

### Outcome

Done on 2026-12-22, in the order of work above, with these differences
from the proposal:

- `tools` builds alex and happy with `cabal build`, not `cabal install`:
  the corpus's packages are pruned, so their source distributions fail
  (`Cabal-6661`, a missing `CHANGELOG.md`). The programs read their
  templates through their `Paths_` modules, so `tools` copies each
  package's data files to the directory that those modules name.
- The stock tools come from the `tutorial` shell of the flake, which now
  has cabal-install 3.16.1.0, alex 3.5.4.2 and happy 2.1.7.
- Each judge of a cabal example has its own `CABAL_DIR`, with an empty
  configuration that names no repository, and its own build directory.
  Messages show the build directory as `dist-newstyle`, and the
  response file that cabal-install hands to `ghc` as `<response file>`.
- `run=NAME` was not needed: a run takes the executable that
  `cabal list-bin` names, so a package that is run has one.
- The probe package builds with the fork's tools once each generated
  module's header imports the Prelude (the fork's RebindableSyntax
  leaves the template's code without it) and its grammar, whose tokens
  cover the token type, has `%token.complete`.
- The open point of "Changes to `check`", item 4, is settled: a deleted
  extension's name, in either field, fails in the solver (`Cabal-7107`);
  a deleted warning flag in `ghc-options` is `GHC-93741`, and an old
  spelling of a kept flag a usage error with no code, after which
  cabal-install reports `Cabal-7125`.
- Left out: a component without `default-language`, which builds the
  same with both compilers; a dependency used only through its
  `MIN_VERSION_` macros or kept for `reexported-modules`; alex's
  identity `fromIntegral` and happy's one-alternative `case`, which the
  fork's tools no longer write.
- The chapters are Package descriptions, Alex lexers and Happy grammars;
  the seventh worked port takes a package with a lexer and a parser
  through eight rounds.

## Open questions

- **The implicit Prelude.** Its behaviour in the fork is expected to
  change, so the tutorial does not extend its treatment for now; the
  section of the Imports and exports chapter that covers it, with its
  example `implicit-prelude`, is revised when the behaviour changes.
- **The title.** "Porting Haskell to GHC-Condensed" is a working title, set
  in `site.yaml`.
- **Hosting and address.** Unchosen; `base_url` in `site.yaml` makes the
  links of `llms.txt` absolute once it is.
- **Search of flag names.** Pagefind splits words at hyphens, so a search
  for `-Wunused-imports` may match loosely; its `--include-characters`
  option may fix that.
