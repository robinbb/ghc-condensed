---
title: Transformations
summary: >-
  The chapters of rewrites, by kind of edit, written and planned.
---

Each chapter gathers the rewrites of one kind: the change that the fork
makes, how to recognise a program that it affects (usually by the
diagnostic code that the fork reports), and how to rewrite that program so
that both compilers accept it.

## Chapters

- [Imports and exports](imports.md): the Prelude is never imported
  implicitly, and syntax uses the names in scope.
- [Patterns](patterns.md): every match must cover every case.

## Planned chapters

- Names and bindings: unused bindings, shadowing, local signatures.
- Types and signatures: quantification, kinds, signatures.
- Classes and instances: methods, canonical definitions, deriving.
- Records: construction, selection and update.
- Syntax and literals: the deleted syntactic extensions.
- Pragmas and options: pragmas, `OPTIONS_GHC` and warning flags.
- Build tools: Cabal package descriptions, Alex lexers and Happy grammars.
