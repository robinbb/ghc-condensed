# Tutorial to-do

## Master's language changes of 2026-12-23

Three commits on master change rules that the tutorial states. Take them
in this order, after the tutorial's compiler is rebuilt from master, so
that `check` sees the new rules.

- **Underscore names no longer make their group used** (1b97e8d48e). A
  name beginning with an underscore is still never reported, but what only
  an unreferenced `_x` mentions is unused too, an error at the top level
  and in a `let` or `where`, whether `_x` is strict or lazy; the message
  adds "It is mentioned by '_x', which is not used either". The pages of
  `-Wunused-top-binds` and `-Wunused-local-binds` and the Bindings chapter
  say only that an underscore name is never reported. Add the consequence,
  with an example of each, and the rewrite: delete the dead tree, or
  reference the underscore binding; an effect wanted from a strict `!_x`
  is written in the body.

- **NamedFieldPuns is removed, hard-coded on** (1ea302058d). A pun is
  always allowed, and a binding named like a record field never counts as
  shadowing it. Pages that now say what is false:
  - the RecordPuns page, which says NamedFieldPuns is still an extension
    and tells the reader to write it in place of `RecordPuns`;
  - Pragmas and options: the examples that name `NamedFieldPuns`, the
    "Old names" section and its rename table;
  - the sixth worked port, which names `RecordPuns`;
  - `-Wname-shadowing`: the field-name exemption.

  Both names are now deleted like any extension that is always on; the
  fork's codes for the old checks are Outdated (GHC-44287, GHC-57365).

- **ImplicitParams is removed, hard-coded off** (d3ffeb4999). `?x` is no
  longer syntax, and an `IP` constraint other than the two behind
  `HasCallStack` and `HasExceptionContext` is GHC-87224. Add a flag page
  with the rewrite (pass the value as an argument, or through a reader),
  index entries for GHC-87224 and the codes the commit made Outdated
  (GHC-91416, GHC-64861, GHC-42974, GHC-51603), and check whether any
  page mentions implicit parameters.

## Gaps from the test port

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
