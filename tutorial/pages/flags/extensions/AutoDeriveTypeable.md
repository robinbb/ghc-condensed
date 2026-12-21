---
title: "AutoDeriveTypeable"
flag: "AutoDeriveTypeable"
kind: extension
summary: >-
  Deleted extension. It did nothing in GHC any more.
codes:
  - GHC-46537
staging:
  - "-Werror=deprecated-flags"
---

## What changed

`AutoDeriveTypeable` has done nothing since GHC 7.10, where every type got
its `Typeable` instance. In ghc-condensed the name is gone, and no program
is affected.

## What to do

- Delete the extension wherever it is named, in either form
  (`AutoDeriveTypeable` or `NoAutoDeriveTypeable`): in `LANGUAGE` pragmas,
  where ghc-condensed rejects it as an unsupported extension (`GHC-46537`),
  and in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Deriving Mechanism.
- Hard-coded: N/A.
- Editions: none.
- Stability: Uncategorized; the user's guide lists the flag as undocumented.
- Notes: A no-op since GHC 7.10, when every type gained a `Typeable`
  instance; it survived only so that old pragmas parsed.
