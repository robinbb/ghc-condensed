---
title: "-Wunicode-bidirectional-format-characters"
flag: "-Wunicode-bidirectional-format-characters"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-03272
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-18.
- Now: Error, no flag. A Unicode explicit bidirectional formatting character
  (U+202A to U+202E, U+2066 to U+2069) anywhere in the text the parser
  reads, comments and literals included, stops the module before it is
  parsed.
- Codes: `PsWarnBidirectionalFormatChars`, renamed
  `PsErrBidirectionalFormatChars`: GHC-03272, an error.
- Groups: `-Wdefault`.
