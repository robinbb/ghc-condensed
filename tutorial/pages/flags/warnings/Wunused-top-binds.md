---
title: "-Wunused-top-binds"
flag: "-Wunused-top-binds"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-40910
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: GHC-40910, `TcRnUnusedName` with the `UnusedNameTopDecl` provenance
  (the code stays live for the others): a top-level definition that is
  neither exported nor used, a function or variable, a type constructor or
  class, a data constructor, a record field or a class method. A name
  beginning with an underscore is never reported; a module without an export
  list is never affected; in an hs-boot file only a definition without a
  parent is reported. The `UnusedNameImported` provenance, which nothing
  produced, is gone.
- Groups: `-W`, `-Wunused-binds`, which it was the last member of: the group
  is gone too.
