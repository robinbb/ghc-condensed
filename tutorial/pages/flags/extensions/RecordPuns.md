---
title: "RecordPuns"
flag: "RecordPuns"
kind: extension
summary: >-
  Deleted extension, an old name of NamedFieldPuns, which is still an
  extension.
codes:
  - GHC-46537
staging:
  - "-Werror=deprecated-flags"
---

## What changed

`RecordPuns` is a deprecated name of NamedFieldPuns, which allows `C { x }`
for `C { x = x }`. ghc-condensed has the current name alone. That extension
is off unless the module names it, as in GHC.

## What to do

- Write `NamedFieldPuns` in its place, as the appendix [Pragmas and
  options](../../pragmas-and-options.md) shows in its section "Old names",
  in `LANGUAGE` pragmas, in `-X` options and in a Cabal file's
  `default-extensions`. ghc-condensed rejects the old name, with `GHC-46537`
  in a pragma and as an unrecognised flag in an option.

::: {include=old-extension-name}
:::

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A deprecated alias of NamedFieldPuns.
