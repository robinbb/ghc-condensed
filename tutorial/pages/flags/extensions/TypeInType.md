---
title: "TypeInType"
flag: "TypeInType"
kind: extension
summary: >-
  Deleted extension, an old name of DataKinds, PolyKinds and KindSignatures
  together, which are always on.
codes:
  - GHC-46537
staging:
  - "-Werror=deprecated-flags"
---

## What changed

`TypeInType` is a deprecated name of [DataKinds](DataKinds.md),
[PolyKinds](PolyKinds.md) and [KindSignatures](KindSignatures.md) together.
ghc-condensed has all three always on.

## What to do

- Delete the extension wherever it is named, in either form (`TypeInType` or
  `NoTypeInType`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as
  an unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A deprecated spelling of PolyKinds, DataKinds and KindSignatures
  together, all now always on.
