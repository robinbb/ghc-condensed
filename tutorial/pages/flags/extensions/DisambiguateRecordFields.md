---
title: "DisambiguateRecordFields"
flag: "DisambiguateRecordFields"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a field in a construction or a pattern
  is found through its constructor.
codes:
  - GHC-46537
staging:
  - "-XDisambiguateRecordFields"
---

## What changed

DisambiguateRecordFields resolves a field in a record construction or a
pattern through the data constructor, and a field in an update among the
fields in scope alone, so that an unrelated name does not make it ambiguous.
GHC2024 includes it, and RecordWildCards and DuplicateRecordFields imply it.
In ghc-condensed the extension is deleted and its behaviour is always on. It
accepts strictly more programs, so a program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`DisambiguateRecordFields` or `NoDisambiguateRecordFields`): in
  `LANGUAGE` pragmas, where ghc-condensed rejects it as an unsupported
  extension (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XDisambiguateRecordFields` turns the extension on for a package of
an older edition. Delete the extension's `LANGUAGE` pragmas before the move
to ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: GHC2024; also implied by RecordWildCards and
  DuplicateRecordFields.
- Stability: Stable.
- Notes: A field in record construction or pattern matching is resolved
  through its data constructor, and a field in an update among the fields in
  scope alone. Accepts strictly more programs; GHC2024 enables it.
