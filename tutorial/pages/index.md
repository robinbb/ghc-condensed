---
title: Introduction
summary: >-
  What ghc-condensed is, what this tutorial teaches, how it is organised,
  and what it offers agents.
---

ghc-condensed is a fork of GHC, taken from GHC's development branch at
commit `3d326d7d28` (version 10.1). Where GHC deprecates, the fork
deletes. A deleted language extension's flag is gone and its behaviour is
hard-coded on or off. A deleted warning flag is gone too, and most of the
diagnostics that such flags controlled are now errors that no flag can turn
off. A program that GHC accepts may therefore be one that ghc-condensed
rejects.

This tutorial teaches how to rewrite such a program so that ghc-condensed
accepts it: its modules, and the files of the tools that build it (Cabal
package descriptions, Alex lexers and Happy grammars). The result is a
program for the fork, not one that serves both compilers. It aims to visit
every kind of change that the fork calls for at least once, each with
examples. It is written for human readers and, above all, for agents that
port code.

## Every example is checked

The examples are not illustrations: each is a program, extracted from the
page's source and compiled with GHC and with ghc-condensed whenever the
tutorial is built. Each example states what each compiler does with it,
and the build checks that statement. When the fork rejects a program, the
page shows the message that the fork printed, captured by that check, so
that the text on the page is the text that a reader will meet.
[Reading the examples](reading.md) explains the conventions.

## How the tutorial is organised

- [The porting loop](porting.md): how to work through a module's errors,
  one diagnostic code at a time, and a list of the changes that no compiler
  reports.
- [Transformations](transformations/index.md): chapters by concept
  (source text, imports, bindings, types, classes, records, patterns,
  syntax, and the build tools), each a sequence of rewrites with their
  examples, and an appendix on pragmas and options.
- [Deleted and changed flags](flags/index.md): a page for each language
  extension and warning flag that the fork deleted or whose default it
  changed, linking to the chapters that treat it.
- [Index of diagnostic codes](codes.md): for each code that the fork
  reports (the `GHC-nnnnn` in a message's first line), the pages and
  examples that treat it. A reader who holds an error starts here.

## For agents

Every page is also published as Markdown, at the same path with `.md` in
place of `.html`. Three files at the site's root serve an agent that ports
code:

- `llms.txt`: the list of pages, with a summary of each.
- `llms-full.txt`: every page in one file.
- `rules.json`: each diagnostic code and each deleted or changed flag,
  mapped to the pages and examples that treat it, with every example's
  files and expected verdicts.

## Status

Every change to the language and to the warnings has its section and its
examples, and every deleted or changed flag its page; the build tools
(cabal-install, alex and happy) have three chapters of their own. The
treatment of the implicit Prelude is provisional, since the fork's
behaviour there is expected to change; the page of ImplicitPrelude still
holds only the fork's record. The fork itself still changes: each page
applies to the version of ghc-condensed named at the foot of the page.
