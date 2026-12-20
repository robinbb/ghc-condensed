---
title: "-Wx-partial"
flag: "-Wx-partial"
kind: category
status: stub
summary: >-
  Deleted warning category. Now: The functions the category warned about are
  gone: `head`, `tail`, `init` and `last` are not in `GHC.Internal.List`, so
  not in `Prelude`, `Data.List`, `GHC.Li...
codes:
  - GHC-63394
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-10.
- Now: The functions the category warned about are gone: `head`, `tail`,
  `init` and `last` are not in `GHC.Internal.List`, so not in `Prelude`,
  `Data.List`, `GHC.List` or `GHC.OldList`, and a use is a scope error
  (GHC-88464); no pragma defines the category, and `-Wx-partial` or
  `-Wno-x-partial` parses as any `-Wx-⟨category⟩` does and controls nothing.
- Codes: GHC-63394 (`TcRnPragmaWarning`), kept for the other categories and
  the plain `WARNING` and `DEPRECATED` pragmas.
- Groups: `-Wdefault` (every `-Wx-⟨category⟩` is on by default, and in
  `-Wextended-warnings`).
