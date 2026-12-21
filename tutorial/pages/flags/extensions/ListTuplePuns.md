---
title: "ListTuplePuns"
flag: "ListTuplePuns"
kind: extension
summary: >-
  Deleted extension, hard-coded on: the syntax of lists and tuples in a type
  names the type constructors.
codes:
  - GHC-46537
staging:
  - "-XListTuplePuns"
---

## What changed

With ListTuplePuns, `[a]` and `(a, b)` in a type are the types of lists and
pairs. Every edition of GHC has the extension on, and only `NoListTuplePuns`
turned it off. In ghc-condensed the extension is deleted and its behaviour
is always on. A program that turned it off writes a tick where it means the
data constructor, as in `'[a]`.

## What to do

- Delete the extension wherever it is named, in either form (`ListTuplePuns`
  or `NoListTuplePuns`): in `LANGUAGE` pragmas, where ghc-condensed rejects
  it as an unsupported extension (`GHC-46537`), and in `-X` options,
  including a Cabal file's `default-extensions`, where it is an unrecognised
  flag.

## Staging with GHC

GHC's `-XListTuplePuns` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024.
- Stability: Uncategorized; the user's guide gives no status (added in
  9.10.1).
- Notes: List, tuple and sum syntax in a type always denotes the type
  constructors and a tick the data constructors; the prefix names `List`,
  `Tuple2`, `Sum2#` of proposal 475 stay. No corpus package used the flag.
