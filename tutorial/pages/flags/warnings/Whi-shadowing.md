---
title: "-Whi-shadowing"
flag: "-Whi-shadowing"
kind: warning
summary: >-
  Deleted warning flag. The flag did nothing in GHC any more, so only its
  name is gone.
codes:
  - GHC-93741
staging:
  - "-Werror=deprecated-flags"
---

## What changed

In GHC the flag `-Whi-shadowing` is deprecated and controls no check: it was
never implemented. In ghc-condensed the name is gone, and no program is
affected.

## What to do

- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. The flag was deprecated at the fork point ("it is not used, and
  was never implemented"): no check ran under it, so nothing changes but the
  flag's recognition.
- Codes: none; the flag controlled no diagnostic.
- Groups: `-Wall`.
