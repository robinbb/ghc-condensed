---
title: "-Wpattern-namespace-specifier"
flag: "-Wpattern-namespace-specifier"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Gone with the syntax: `import M (pattern P)`
  and `module M (pattern P)` are parse errors, and `data P` is the form
  (ExplicitNamespaces is hard-coded on); `-W...
codes:
  - GHC-68383
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-14.
- Now: Gone with the syntax: `import M (pattern P)` and
  `module M (pattern P)` are parse errors, and `data P` is the form
  (ExplicitNamespaces is hard-coded on); `-Wcompat` is empty.
- Codes: `PsWarnPatternNamespaceSpecifier`: GHC-68383, `Outdated`; the hints
  `SuggestDataKeyword` and `ImportItemRemovePattern` and the AST constructor
  `IEPattern` went with it.
- Groups: `-Wcompat`.
