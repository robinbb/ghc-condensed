---
title: "NullaryTypeClasses"
flag: "NullaryTypeClasses"
kind: extension
summary: >-
  Deleted extension. Classes without parameters are always allowed.
codes:
  - GHC-46537
staging:
  - "-Werror=deprecated-flags"
---

## What changed

`NullaryTypeClasses` is a deprecated name for a part of
[MultiParamTypeClasses](MultiParamTypeClasses.md), which ghc-condensed has
always on.

## What to do

- Delete the extension wherever it is named, in either form
  (`NullaryTypeClasses` or `NoNullaryTypeClasses`): in `LANGUAGE` pragmas,
  where ghc-condensed rejects it as an unsupported extension (`GHC-46537`),
  and in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A no-op since GHC 7.10, when MultiParamTypeClasses came to cover
  nullary classes.
