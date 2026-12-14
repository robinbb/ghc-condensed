# Deleted warning flags

**39 warning flags deleted.**

Beside the language extensions
([DELETED-EXTENSIONS.md](DELETED-EXTENSIONS.md)) this fork deletes warning
flags: the flag disappears from the compiler in every spelling (`-W`,
`-Wno-`, `-Werror=`, `-Wwarn=` and `-Wno-error=`, all unrecognised
afterwards; the `-fwarn-` and `-fno-warn-` spellings of every flag went on
2026-12-13, with `-Wnot`), its diagnostic is hard-coded or deleted, and
the tree, the testsuite and the external package corpus are made clean in
the same commit, whose message is the detailed record of what the removal
touched. The entries below are alphabetical. For each flag it gives:

- **Deleted**: the date of the removal.
- **Now**: what the diagnostic is without the flag: an error with no flag,
  which stops the module under `-w` and `-Wwarn` too, or a warning no flag
  controls where an error would not fail the build, or gone, when the
  diagnostic is deleted with the flag.
- **Codes**: the diagnostic codes the flag controlled, with their
  constructors, and what became of each; a code retired with the flag is
  marked `Outdated` in `GHC.Types.Error.Codes`.
- **Groups**: the warning groups that enabled the flag before its deletion,
  from `GHC.Driver.Flags` at the fork point, commit 3d326d7d28: `-Wdefault`
  (on with no flag), `-W` (which `-Wextra` and `-Wall` include), `-Wall` or
  `-Wunused-binds` (a group whose last member, `-Wunused-top-binds`, went
  on 2026-12-13, and the group with it).
- **Files**: the files the removal commit edits, by area, the corpus apart.
- **Lines**: lines added and deleted by the removal commit, and the net
  change, counted over the whole repository except `hadrian/`,
  `external-packages/` and this file. A positive net change is explained in
  a few words.
- **Notes**: in at most three lines, what a later edit has to live with: the
  cases never reported, the tools that find or fix the sites, the traps met.

`-Wdodgy-imports`

- Deleted: 2026-11-30.
- Now: Error, no flag.
- Codes: `TcRnDodgyImports`: GHC-99623 (a `T(..)` item with nothing to bring
  along: a synonym, an abstract type, an associated type, a class without
  methods), GHC-61689 (a `hiding` clause naming what the module does not
  export) and GHC-10237 (a child the hidden parent lacks), errors with the
  warning's messages.
- Groups: `-W`.
- Files: compiler 36, docs 3, testsuite 15, libraries 61, utils 8, m4 1,
  hadrian 3, flake.nix, flake.lock, README.md, CLAUDE.md,
  `build-warnings/baseline.txt`; corpus 170 and the manifest,
  `lib/strip.rb`.
- Lines: +552 −647, net −95.
- Notes: The bootstrap moves to GHC 9.14.1 in this commit (flake.nix pins
  nixos-26.05): 9.12 has no `data` in those lists, and the stage-0 sources
  hold 230 such items, which would otherwise need both forms under CPP.

`-Wnot`

- Deleted: 2026-12-13.
- Now: Gone. A deprecated spelling of `-w`, which turns every warning off.
- Codes: none.
- Groups: none; a spelling of `-w`.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The `-fwarn-⟨wflag⟩` and `-fno-warn-⟨wflag⟩` spellings of every
  flag went in the same commit: an old spelling in a pragma is GHC-04924,
  on the command line a usage error.

`-Wbadly-staged-types`

- Deleted: 2026-12-13.
- Now: Gone. The deprecated old name of `-Wbadly-levelled-types`, which
  stays.
- Codes: none; the name controlled `-Wbadly-levelled-types`.
- Groups: `-Wdefault`, through the current name.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The current name is the only spelling.

`-Wcompat-unqualified-imports`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("This warning no
  longer does anything; see GHC #24904"): no check ran under it.
- Codes: `TcRnCompatUnqualifiedImport`: GHC-82347, `Outdated` already.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The tests of the deprecation message (T17244A, B, C) are deleted.

`-Wduplicate-constraints`

- Deleted: 2026-12-13.
- Now: Gone. A deprecated name subsumed by `-Wredundant-constraints`,
  which stays; the flag enabled that check under the old name.
- Codes: none; the name controlled `-Wredundant-constraints`.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The current name is the only spelling.

`-Wforall-identifier`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("forall is no longer a valid
  identifier"): no check ran under it.
- Codes: `TcRnForallIdentifier`: GHC-64088, `Outdated` already.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wimplicit-kind-vars`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("it is now an error"): no
  check ran under it.
- Codes: none.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wloopy-superclass-solve`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("it is now an error"): no
  check ran under it.
- Codes: `TcRnLoopySuperclassSolve`: GHC-36038, `Outdated` already.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wmissing-exported-sigs`

- Deleted: 2026-12-13.
- Now: Gone. The deprecated old name of
  `-Wmissing-exported-signatures`, which stays.
- Codes: none; the name controlled `-Wmissing-exported-signatures`.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The current name is the only spelling.

`-Wmissing-local-sigs`

- Deleted: 2026-12-13.
- Now: Gone. The deprecated old name of `-Wmissing-local-signatures`,
  which stays.
- Codes: none; the name controlled `-Wmissing-local-signatures`.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The current name is the only spelling.

`-Wmissing-monadfail-instances`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("fail is no longer a
  method of Monad"): no check ran under it.
- Codes: none.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wnoncanonical-monadfail-instances`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("fail is no
  longer a method of Monad"): no check ran under it.
- Codes: none.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: Named only in cabal `ghc-options` under `impl(ghc < 8.8)`
  conditions (Cabal, Cabal-syntax, cabal-install, cabal-install-solver,
  parsec and 24 corpus cabal files), which go.

`-Wsemigroup`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("Semigroup is now a superclass of
  Monoid"): no check ran under it.
- Codes: none.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wwarnings-deprecations`

- Deleted: 2026-12-13.
- Now: Gone. The compatibility spelling of `-Wdeprecations`, the
  default warning category of `WARNING` and `DEPRECATED` pragmas, which
  stays.
- Codes: none; the name controlled the `deprecations` category.
- Groups: `-Wdefault`, as the category is on by default.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: `strip.rb` renames it in corpus pragmas and cabal options
  (`RENAMED_WARNINGS`); hspec-discover writes `-Wno-deprecations` into the
  Spec header it generates.

`-Wtrustworthy-safe`

- Changed: 2026-12-13.
- Now: On by default (`-Wdefault`; upstream has it in `-Wall`): a module
  marked `Trustworthy` that safe inference finds `Safe` warns under plain
  flags; `-Wno-trustworthy-safe` turns it off.
- Codes: GHC-19244, `DriverMarkedTrustworthyButInferredSafe`, kept; its
  bracket says `(in -Wdefault)`.
- Groups: `-Wdefault` (was `-Wall`).
- Files: compiler 1, docs 2, testsuite 5; corpus 182 (181 modules of 17
  packages and their project copies marked Safe, `manifest.yaml`).
- Lines: +15 −6, net +9.
- Notes: Only a Haskell2010 or Haskell98 module can warn (GHC2021's
  GeneralizedNewtypeDeriving and DerivingVia are unsafe for inference). The
  corpus modules that warned are marked Safe, but for eight with RULES,
  which Safe drops.

## Deleted warning categories

A warning category is a name a `WARNING in "x-name"` pragma gives and a
`-Wx-name` flag controls; the flag parser accepts any name, so deleting a
category means deleting what defines it. The count at the top is of flags.

`-Wx-partial`

- Deleted: 2026-12-10.
- Now: The functions the category warned about are gone: `head`, `tail`,
  `init` and `last` are not in `GHC.Internal.List`, so not in `Prelude`,
  `Data.List`, `GHC.List` or `GHC.OldList`, and a use is a scope error
  (GHC-88464); no pragma defines the category, and `-Wx-partial` or
  `-Wno-x-partial` parses as any `-Wx-⟨category⟩` does and controls nothing.
- Codes: GHC-63394 (`TcRnPragmaWarning`), kept for the other categories and
  the plain `WARNING` and `DEPRECATED` pragmas.
- Groups: `-Wdefault` (every `-Wx-⟨category⟩` is on by default, and in
  `-Wextended-warnings`).
- Files: compiler 95, libraries 75, utils 12, ghc 2, testsuite 170, nofib
  107, docs 2, build-warnings 1, hadrian 3, CLAUDE.md; corpus 863 (861
  package files, `manifest.yaml`, `typecheck.rb`).
- Lines: +2190 −2067, net +123 (the CPP pairs that keep a hiding clause for
  the bootstrap base, Hadrian's Paths rewrite, the CLAUDE.md paragraphs and
  the testsuite's re-accepted expected outputs).
- Notes: Sites from HIE files (`sweep.rb --hie`); a use is `NE.head
  (expectNonEmpty xs)` (compiler) or `maybe (error ..) NE.head (NE.nonEmpty
  xs)`; a stage-0 module keeps a hiding clause under CPP.
