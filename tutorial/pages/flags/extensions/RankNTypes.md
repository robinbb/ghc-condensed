---
title: "RankNTypes"
flag: "RankNTypes"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XRankNTypes"
---

## Staging with GHC

GHC's `-XRankNTypes` turns the extension on in every module, as the fork
does. The `LANGUAGE` pragmas that name it can then be deleted. GHC cannot
be made to reject them, so delete them before the move to ghc-condensed,
which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by ImpredicativeTypes.
- Stability: Stable.
- Notes: A type may have any rank. Higher-rank types are everywhere and
  GHC2021 enables them; the rank-1 restriction protected nothing.
