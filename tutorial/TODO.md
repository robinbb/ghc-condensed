# Tutorial to-do

Gaps found by the test port of 2026-12-23: two Hackage packages outside
the corpus, hscolour 1.25 and language-c 0.10.2, each ported by an agent
that had only the built tutorial. Both ports build, and behave as the GHC
builds do on every input compared. Each item says what the port met and
where the fix belongs; every new claim needs an example that `check`
passes.

- **A partial selector on an abstract type** (`GHC-17335`; Records,
  "Selectors that may fail"). The rewrite there matches the constructor in
  the module that uses the selector, which is impossible when the type is
  exported without its constructors (language-c's
  `Language.C.Data.Position` exports `Position()` and the fields
  `posRow`, `posColumn` and `posOffset`). The port added total accessors
  to the defining module and exported them. Add this case, with that
  shape, and say that it grows the module's interface.

- **Happy grammars** (Happy grammars):
  - Two terminals with the same token pattern (language-c's `__fp16` and
    `_Float16`, both `CTokFloatN 16 False _`): happy's token `case` then
    has a redundant alternative, `GHC-53633`, which `%token.complete` does
    not cure. The second terminal can never be produced; delete it and its
    productions. Add a section, and link it from the index entry of
    `GHC-53633`.
  - Tabs in a `.y` file (`GHC-94817`): the fork reports the generated
    module's first tab, and happy moves the first line of each action to
    another column, so the Source text chapter's column rule does not
    apply as written. Say which tabs are safe to expand (leading
    whitespace that happy copies whole, the space between a rule and its
    action, `%token` patterns) and which need care.
  - Errors in a grammar's own code are reported at lines of the generated
    module. Say so where the chapter's last section speaks of it, and name
    the typical findings, which happy's `-w` pragma hid from GHC: unused
    imports in the header, and `case $1 of` matches on a token without a
    catch-all.
  - Alex: name the wrapper functions that a lexer defines for the stock
    alex's template and that the fork's alex no longer calls
    (`alexGetChar`, and `alexInputPrevChar` where the lexer defines it),
    which are then unused, `GHC-40910`.

- **Patterns** (Patterns, "A match that can fail" and "Pattern
  bindings"):
  - Add an example of a pattern binding that binds several variables,
    rewritten to a `case` that returns them in a tuple, and say how to keep
    the point at which it fails under lazy evaluation.
  - Say that the added `error` alternative raises an `ErrorCall`, where
    the failed match raised a `PatternMatchFail` (or a failed selector a
    `RecSelError`): the exit status stays, but the message on standard
    error changes, and a handler for the old exception no longer catches
    it. hscolour's `-acss` mode met this on input whose last line is the
    annotations marker.

- **Smaller gaps:**
  - Names and bindings, "Shadowing": when the inner binding repeats the
    definition that it shadows (hscolour's local
    `exitSuccess = exitWith ExitSuccess`), delete it, and do not rename
    it.
  - Names and bindings, unused top-level definitions: a rule for choosing
    between deleting a definition and exporting it, for example to export
    it when the module is exposed and its export list already offers
    definitions of that kind.
  - Library changes: an example of `last` after a test for the empty list,
    with `NE.nonEmpty` and `NE.last`.
  - Imports and exports, under CPP: an import inside a CPP branch that an
    unconditional import of the same module already covers is redundant,
    `GHC-66111`; and a Prelude name that only one branch uses needs a
    separate import list in each branch.
  - The porting loop: what to do when stock GHC is not available. Go
    straight to the fork; the staging stage only saves rounds.
