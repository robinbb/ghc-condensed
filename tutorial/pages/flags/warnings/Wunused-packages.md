---
title: "-Wunused-packages"
flag: "-Wunused-packages"
kind: changed-default
status: stub
summary: >-
  Default changed. Now: On, and an error, by default;
  `-Wwarn=unused-packages` (or a bare `-Wwarn`) makes it a warning,
  `-Wno-unused-packages` turns it off.
codes:
  - GHC-42258
staging:
  - "-Werror=unused-packages"
---

## Staging with GHC

GHC's `-Werror=unused-packages` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-unused-packages`, `-w`) overrides it, so delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Changed: 2026-12-08.
- Now: On, and an error, by default; `-Wwarn=unused-packages` (or a bare
  `-Wwarn`) makes it a warning, `-Wno-unused-packages` turns it off.
- Codes: GHC-42258, `DriverUnusedPackages`, kept; a package loaded with
  `-fplugin`, re-exported with `-reexported-module` or exposed by a package
  environment file is not reported, an indefinite Backpack dependency
  neither, and the message names the home unit.
- Groups: `-Wdefault`.
