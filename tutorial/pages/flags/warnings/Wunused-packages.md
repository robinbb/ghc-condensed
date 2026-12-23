---
title: "-Wunused-packages"
flag: "-Wunused-packages"
kind: warning
summary: >-
  Deleted warning flag. A package that the options name and no module uses
  is an error, GHC-42258, whatever the flags.
codes:
  - GHC-42258
staging:
  - "-Werror=unused-packages"
---

## What changed

In GHC, `-Wunused-packages`, off by default, warns about a package that is
named by `-package` or `-package-id`, as Cabal names each entry of
`build-depends`, and that no module uses. In ghc-condensed the flag is
deleted and such a package is an error, `GHC-42258`, under `-w` too. The
fork judges a home unit only when it knows all of the unit's modules: when
`ghc --make` or `ghc -M` took the unit's targets from the command line,
which is the case for every component that Cabal builds. GHCi, `ghc -e`,
`runghc` and programs that use the GHC API are never checked.

## What to do

- Delete the option, or the entry of `build-depends`, as the appendix
  [Pragmas and options](../../pragmas-and-options.md) shows in its section
  "Packages that no module uses".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Wwarn=`, `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in
  `ghc-options` fields and on command lines.

::: {include=unused-package}
:::

## Staging with GHC

GHC's `-Werror=unused-packages` makes its warning an error with the fork's
code, `GHC-42258`.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-20 (an error by default since 2026-12-08).
- Now: Error, no flag, for a complete home unit: the targets `ghc --make`
  or `ghc -M` took from the command line, each unit with one of them.
  GHCi, `ghc -e`, `runghc` and GHC API programs are never checked.
- Codes: GHC-42258, `DriverUnusedPackages`, an error naming the home unit.
- Groups: none.
