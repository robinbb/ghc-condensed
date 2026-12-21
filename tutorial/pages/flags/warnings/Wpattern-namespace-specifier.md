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
