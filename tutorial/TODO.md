# Tutorial to-do

## Gaps from the test port

Gaps found by the test port of 2026-12-23: two Hackage packages outside
the corpus, hscolour 1.25 and language-c 0.10.2, each ported by an agent
that had only the built tutorial. Both ports build, and behave as the GHC
builds do on every input compared. Each item says what the port met and
where the fix belongs; every new claim needs an example that `check`
passes.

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
