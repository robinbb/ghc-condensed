---
title: "NamedFieldPuns"
flag: "NamedFieldPuns"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a record field may always be punned,
  and a variable named like a field never shadows it.
codes:
  - GHC-46537
staging:
  - "-XNamedFieldPuns"
---

## What changed

NamedFieldPuns allows `C { x }` for `C { x = x }`, in a construction, a
pattern and an update. GHC2021 and GHC2024 include it. In ghc-condensed
the extension is deleted and its behaviour is always on, so every program
that GHC accepts means the same in the fork.

GHC also exempts from `-Wname-shadowing` a variable named like a record
field, but only under NamedFieldPuns or RecordWildCards. The fork, where
shadowing is an error, exempts such a variable always, so a Haskell2010
module that binds one is accepted ([Names and
bindings](../../transformations/bindings.md), section "Shadowing").

## What to do

- Delete the extension wherever it is named, in either form
  (`NamedFieldPuns` or `NoNamedFieldPuns`), and its old name `RecordPuns`
  ([RecordPuns](RecordPuns.md)): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and
  in `-X` options, including a Cabal file's `default-extensions`, where it
  is an unrecognised flag.

::: {include=deleted-extension-names}
:::

## Staging with GHC

GHC's `-XNamedFieldPuns` turns the extension on for a module that does not
have it, a Haskell2010 module among them, and with it the exemption from
`-Wname-shadowing` for a variable named like a record field. Delete the
extension's `LANGUAGE` pragmas before the move to ghc-condensed, which
rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: A field may always be punned, `C {x}` for `C {x = x}`, in
  construction, patterns and updates, and a binding named like a field never
  counts as shadowing. In GHC2021; RecordPuns was its alias.
