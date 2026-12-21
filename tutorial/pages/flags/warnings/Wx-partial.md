---
title: "-Wx-partial"
flag: "-Wx-partial"
kind: category
summary: >-
  Deleted warning category, with the functions that it warned about:
  `head`, `tail`, `init` and `last` are gone from the Prelude and
  `Data.List`.
codes:
  - GHC-61689
  - GHC-88464
staging:
  - "-Werror=x-partial"
---

## What changed

In GHC, the `x-partial` warning category (on by default) warns about uses
of `head` and `tail`, which fail on an empty list. ghc-condensed removes
the functions themselves, with `init` and `last`: they are not in
`Prelude`, `Data.List`, `GHC.List` or `GHC.OldList`. An import item that
names one is an error, `GHC-61689`, and a use under a whole import a name
not in scope, `GHC-88464`.

## What to do

- Rewrite each use with `Data.List.NonEmpty`, with a pattern match, or, for
  `tail`, with `drop 1` where an empty result is right, as the
  [Library changes](../../transformations/library.md) chapter shows.
- No module defines the category any more. `-Wx-partial` and
  `-Wno-x-partial` are still accepted, as every `-Wx-⟨category⟩` is, and
  control nothing, so they can be deleted.

::: {include=head-of-list}
:::

## Staging with GHC

GHC's `-Werror=x-partial` makes its warning about `head`, `tail`, `init` and
`last` an error, `GHC-63394`. GHC reports each use, where the fork reports
the import item that names the function, or a use under a whole import of
the Prelude; the rewrites are the same, as the [Library
changes](../../transformations/library.md) chapter shows. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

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
