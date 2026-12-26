---
title: "RecordPuns"
flag: "RecordPuns"
kind: extension
summary: >-
  Deleted extension, an old name of NamedFieldPuns, which is now always on.
codes:
  - GHC-46537
staging:
  - "-Werror=deprecated-flags"
---

## What changed

`RecordPuns` is a deprecated name of NamedFieldPuns, which allows `C { x }`
for `C { x = x }`. In ghc-condensed both names are deleted, and puns are
always allowed ([NamedFieldPuns](NamedFieldPuns.md)).

## What to do

- Delete the name, as the appendix [Pragmas and
  options](../../pragmas-and-options.md) shows in its section "Old names":
  in `LANGUAGE` pragmas, in `-X` options and in a Cabal file's
  `default-extensions`. ghc-condensed rejects it, with `GHC-46537` in a
  pragma and as an unrecognised flag in an option.

::: {include=old-extension-name}
:::

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".
Its message advises `NamedFieldPuns` in place of the old name; the fork
rejects that name too, so delete both.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A deprecated alias of NamedFieldPuns.
