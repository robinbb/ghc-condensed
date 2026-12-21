---
title: "-Wunused-packages"
flag: "-Wunused-packages"
kind: changed-default
summary: >-
  Changed default. A package that the options name and no module uses is an
  error, GHC-42258, unless an option says otherwise.
codes:
  - GHC-42258
staging:
  - "-Werror=unused-packages"
---

## What changed

`-Wunused-packages` reports a package that is named by `-package` or
`-package-id`, as Cabal names each entry of `build-depends`, and used by no
module. In GHC it is off by default. In ghc-condensed it is on by default,
and an error, `GHC-42258`. The flag stays: `-Wwarn=unused-packages` makes
the error a warning, and `-Wno-unused-packages` turns it off.

## What to do

- Delete the option, or the entry of `build-depends`, as the appendix
  [Pragmas and options](../../pragmas-and-options.md) shows in its section
  "Packages that no module uses".

::: {include=unused-package}
:::

## Staging with GHC

GHC's `-Werror=unused-packages` gives GHC the fork's default, with the
fork's code, `GHC-42258`.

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
