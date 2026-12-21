---
title: Reading the examples
summary: >-
  The conventions of the examples - their captions, verdicts, captured
  messages and output - and why every example imports the Prelude
  explicitly.
---

## An example and its variants

An example is a small, complete program. Most examples come in two
variants: *before*, a program that GHC accepts and ghc-condensed rejects,
and *after*, the same program rewritten so that ghc-condensed accepts it.
Some examples have other variants: *wrong*, a tempting rewrite that
ghc-condensed rejects too, shown so that it is not made, or an
intermediate step of a longer rewrite, such as *halfway*. A caption
precedes each variant. It names the example and states the verdict of each
compiler that judges it: GHC and ghc-condensed for a *before* variant,
which is the program as GHC accepts it, and ghc-condensed alone for every
other variant, which is code written for the fork. Most variants also
have a verdict of GHC under the options that stage the section's change
(*GHC with* `-Werror=tabs`, for example), which shows how nearly GHC can
be made to behave like the fork ([The porting loop](porting.md)). A
verdict is one of:

- *accepts it*: the program compiles without error.
- *rejects it with* `GHC-nnnnn`: compilation fails, and the compiler's
  messages include that diagnostic code, which links to the
  [index of codes](codes.md).

The caption then says whether those verdicts were checked when the page was
built, and against which compiler and options. A verdict that has not been
checked is a claim of the author's, not yet a fact.

After the code come the messages of a compiler that rejected the program,
exactly as it printed them, and, for a program that the tutorial runs, its
output. When the variants of an example are run, the check requires that
they all print the same output and exit in the same way, GHC's build of
the original as much as the fork's build of the rewrite: the rewrite has
not changed what the program does.

## Why every example imports the Prelude

ghc-condensed never imports the Prelude implicitly, and the names that
literals and `do` blocks use are those in scope (RebindableSyntax is
always on). So every example's module lists what it takes from the
Prelude, including names that the source never spells out, such as
`fromInteger` for an integer literal. GHC accepts such a module too. The
chapter on [imports](transformations/imports.md) explains these rewrites;
the other chapters' examples simply follow them.

An unused import is an error in ghc-condensed, so every name in an
example's import list is used.
