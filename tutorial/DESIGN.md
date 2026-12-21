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
    examples that treat it, with each example's files and verdicts.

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
    "Open questions"): Cabal package descriptions, Alex lexers, Happy
    grammars.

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

## Open questions

- **The implicit Prelude.** Its behaviour in the fork is expected to
  change, so the tutorial does not extend its treatment for now; the
  section of the Imports and exports chapter that covers it, with its
  example `implicit-prelude`, is revised when the behaviour changes.
- **Examples beyond `ghc --make`.** A Cabal package, an Alex lexer or a
  Happy grammar needs a build of its own (`cabal build` against each
  compiler, with the corpus's patched alex and happy); the attribute that
  selects it is not designed yet.
- **The title.** "Porting Haskell to GHC-Condensed" is a working title, set
  in `site.yaml`.
- **Hosting and address.** Unchosen; `base_url` in `site.yaml` makes the
  links of `llms.txt` absolute once it is.
- **Codes' descriptions.** The index of codes lists pages only; a short
  description of each code (from `GHC.Types.Error.Codes` or the error
  message index) would help a reader who arrives with an error.
- **Search of flag names.** Pagefind splits words at hyphens, so a search
  for `-Wunused-imports` may match loosely; its `--include-characters`
  option may fix that.
