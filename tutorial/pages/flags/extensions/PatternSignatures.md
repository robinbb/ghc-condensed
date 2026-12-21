---
title: "PatternSignatures"
flag: "PatternSignatures"
kind: extension
summary: >-
  Deleted extension, an old name of ScopedTypeVariables, which is always on.
codes:
  - GHC-46537
staging:
  - "-XScopedTypeVariables"
  - "-Werror=deprecated-flags"
---

## What changed

`PatternSignatures` is a deprecated name of
[ScopedTypeVariables](ScopedTypeVariables.md), which ghc-condensed has
always on.

## What to do

- Delete the extension wherever it is named, in either form
  (`PatternSignatures` or `NoPatternSignatures`): in `LANGUAGE` pragmas,
  where ghc-condensed rejects it as an unsupported extension (`GHC-46537`),
  and in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: N/A.
- Editions: none.
- Stability: Uncategorized; the user's guide lists the flag as undocumented.
- Notes: A deprecated alias of ScopedTypeVariables.
