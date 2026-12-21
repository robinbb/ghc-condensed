---
title: "-Wgadt-mono-local-binds"
flag: "-Wgadt-mono-local-binds"
kind: warning
summary: >-
  Deleted warning flag. The check is gone: it warned only without
  MonoLocalBinds, which is always on.
codes:
  - GHC-93741
staging: []
---

## What changed

In GHC, `-Wgadt-mono-local-binds`, on by default, warns about a match on a
GADT, or on a pattern synonym that brings an equality into scope, in a
module without MonoLocalBinds. ghc-condensed has MonoLocalBinds always on,
so the warning could never fire, and it went with its flag.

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
- Now: Gone. A match on a GADT, or on a pattern synonym whose provided
  context holds an equality, never warns; GHC warned only under
  NoMonoLocalBinds.
- Codes: GHC-58008, `TcRnGADTMonoLocalBinds`, retired (`Outdated`).
- Groups: `-Wdefault`.
