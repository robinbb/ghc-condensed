---
title: "TypeFamilies"
flag: "TypeFamilies"
kind: extension
summary: >-
  Deleted extension, hard-coded on: type families, data families and
  associated types may be declared.
codes:
  - GHC-46537
staging:
  - "-XTypeFamilies"
---

## What changed

TypeFamilies is in no edition of GHC. In GHC it implies MonoLocalBinds,
KindSignatures and ExplicitNamespaces, which ghc-condensed also has always
on. In ghc-condensed the extension is deleted and its behaviour is always
on. The change that a program can notice comes from MonoLocalBinds.

## What to do

- If a local binding no longer has the type that its uses need, give it a
  signature, as the [Types and signatures](../../transformations/types.md)
  chapter shows in its section "Local bindings used at two types".
- Delete the extension wherever it is named, in either form (`TypeFamilies`
  or `NoTypeFamilies`): in `LANGUAGE` pragmas, where ghc-condensed rejects
  it as an unsupported extension (`GHC-46537`), and in `-X` options,
  including a Cabal file's `default-extensions`, where it is an unrecognised
  flag.

## Staging with GHC

GHC's `-XTypeFamilies` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: Type and data families and associated types may always be declared.
  Every program accepted without the flag means the same with it, since
  MonoLocalBinds, KindSignatures and ExplicitNamespaces are on.
