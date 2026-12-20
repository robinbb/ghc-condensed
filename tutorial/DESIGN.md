# Design of the tutorial

The tutorial teaches readers, above all agents, how to rewrite a Haskell
program that GHC 10 and its tools (Cabal, Alex, Happy) accept so that
ghc-condensed accepts it too. It aims to visit every kind of change that
the fork calls for at least once, with examples, explained. This file
records the decisions taken on 2026-12-20 and their reasons.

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
    literate code does; `check` extracts it, compiles each variant with
    both compilers, compares the outcome with the page's expected verdicts,
    and records the messages and the output. The approach follows the
    TypeScript handbook's checked samples and Scala's mdoc, whose failing
    blocks carry their expected errors. A plain literate Haskell file
    cannot serve: it is one module, and a page holds many programs, some
    of which must fail.

4.  **The reference compiler is the fork point.** "GHC 10" means GHC built
    from commit `3d326d7d28`, the fork point (in-tree version 10.1): it is
    the baseline against which every deletion was measured, and nixpkgs
    has no GHC 10.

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

## Open questions

- **The reference compiler is not built.** It needs a worktree at
  `3d326d7d28` and a Hadrian build into a build root of its own (about 20
  minutes); whether the fork point builds with the current Nix shell's
  bootstrap compiler (9.14.1) is unverified. Until then every GHC verdict
  is unchecked, and `build --strict` fails.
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
