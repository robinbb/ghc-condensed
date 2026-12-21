---
title: "-Wsimplifiable-class-constraints"
flag: "-Wsimplifiable-class-constraints"
kind: warning
summary: >-
  Deleted warning flag. The check is gone: it warned only without
  MonoLocalBinds, which is always on.
codes:
  - GHC-93741
staging: []
---

## What changed

In GHC, `-Wsimplifiable-class-constraints`, on by default, warns about a
class constraint in a signature that an instance could simplify, such as
`Eq [a]`, in a module without MonoLocalBinds. ghc-condensed has
MonoLocalBinds always on, so the warning could never fire, and it went with
its flag.

## What to do

- Nothing in the program: The warning concerned programs that
  NoMonoLocalBinds let through, and that extension is off for good, so there
  is no rewrite.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

## Staging with GHC

There is nothing to stage beyond
[MonoLocalBinds](../extensions/MonoLocalBinds.md): GHC's `-XMonoLocalBinds`
silences the warning, as the fork does.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15.
- Now: Gone. A class constraint in a signature that a top-level instance
  could simplify (`Eq [a] => ...`) is accepted silently; GHC checked it only
  under NoMonoLocalBinds, which went in the same commit.
- Codes: GHC-62412, `TcRnSimplifiableConstraint`, retired (`Outdated`).
- Groups: `-Wdefault`.
