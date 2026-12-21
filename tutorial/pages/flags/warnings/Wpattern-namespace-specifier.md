---
title: "-Wpattern-namespace-specifier"
flag: "-Wpattern-namespace-specifier"
kind: warning
summary: >-
  Deleted warning flag, with the syntax that it warned about: the keyword
  `pattern` in an import or export list is a parse error; `data` takes its
  place.
codes:
  - GHC-58481
  - GHC-93741
staging:
  - "-Werror=pattern-namespace-specifier"
---

## What changed

In GHC, `-Wpattern-namespace-specifier` (in `-Wcompat`) warns about the
keyword `pattern` before a pattern synonym in an import or export list,
and suggests `data` instead. ghc-condensed has removed that syntax: the
keyword there is a parse error, `GHC-58481`, and the flag went with it,
leaving `-Wcompat` empty.

## What to do

- Write `data` where an import or export list wrote `pattern`, as the
  [Imports and exports](../../transformations/imports.md) chapter shows in
  its section "The `pattern` namespace".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=pattern-namespace}
:::

## Staging with GHC

GHC's `-Werror=pattern-namespace-specifier` makes its warning about the
keyword an error, with its own code, `GHC-68383`, where the fork reports a
parse error. The rewrite, `data`, is the same, and GHC accepts it under the
option, as the [Imports and exports](../../transformations/imports.md)
chapter's section "The `pattern` namespace" shows. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Gone with the syntax: `import M (pattern P)` and
  `module M (pattern P)` are parse errors, and `data P` is the form
  (ExplicitNamespaces is hard-coded on); `-Wcompat` is empty.
- Codes: `PsWarnPatternNamespaceSpecifier`: GHC-68383, `Outdated`; the hints
  `SuggestDataKeyword` and `ImportItemRemovePattern` and the AST constructor
  `IEPattern` went with it.
- Groups: `-Wcompat`.
