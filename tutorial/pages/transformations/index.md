---
title: Transformations
summary: >-
  The chapters of rewrites, by concept, in the order in which they are
  written.
---

Each chapter gathers the rewrites of one kind: the change that the fork
makes, how to recognise a program that it affects (usually by the
diagnostic code that the fork reports), and how to rewrite that program so
that ghc-condensed accepts it.

## Chapters

The chapters are listed in the order in which they are written, roughly
the order in which a porter meets the errors. Those with a link are
written or begun; the others are planned.

1.  [Source text](source-text.md): tabs, layout without
    NondecreasingIndentation, bidirectional formatting characters.
2.  [Imports and exports](imports.md) (begun): the names that literals,
    `do` and negation need, unused and dodgy imports, dodgy and duplicate
    exports, the `pattern` namespace, level imports.
3.  [Library changes](library.md): `head`, `tail`, `init` and `last`,
    files that a child process no longer inherits, the output of a script
    that `runghc` runs, and what differs because the C library is musl.
4.  [Names and bindings](bindings.md): shadowing, unused pattern
    variables, unused top-level definitions, unused local bindings, unused
    `forall` binders, unused type patterns, record wildcards that bind
    nothing, pattern bindings that bind no variable.
5.  [`do` notation](do-notation.md): discarded results,
    ApplicativeDo, RecursiveDo, QualifiedDo.
6.  [Classes and instances](classes.md): derived `Typeable`,
    missing methods, non-canonical instances, deriving without a strategy,
    overlapping and incoherent instances.
7.  [Types and signatures](types.md): local signatures, type variables that
    are now in scope, bindings that generalise without the monomorphism
    restriction, identity conversions, deep subsumption, `Type` for `*`,
    kind signatures where CUSKs served, kinds that are now generalised,
    polymorphic types inside other types.
8.  [Records](records.md): missing fields, updates that only a type
    disambiguates, selectors and updates that may fail.
9.  [Patterns](patterns.md): incomplete and redundant matches,
    inaccessible code, the model limit, n+k patterns.
10. [Syntax and literals](syntax.md): Arrows, datatype contexts,
    NumDecimals, QualifiedStrings, MultilineStrings, overflowed literals,
    empty enumerations, negation and subtraction, operators with a space on
    one side.
11. [Optimisation pragmas](pragmas.md): rules, SPECIALISE and UNPACK
    pragmas, strictness flags on unlifted fields.
12. [Package descriptions](packages.md): the fork's cabal-install and the
    modules that it writes, extension names, warning flags and unused
    dependencies in a description, custom setup scripts.
13. [Alex lexers](alex.md): the fork's alex, the Prelude that a lexer's
    header imports, the lexer's own code.
14. [Happy grammars](happy.md): the fork's happy, the Prelude that a
    grammar's header imports, `%token.complete`, the grammar's own code.

## Appendix

[Pragmas and options](../pragmas-and-options.md): deleted extension names in
`LANGUAGE` pragmas, old names, deleted warning flags and the `-fwarn-`
spellings, unrecognised and misplaced pragmas, documentation comments that
document nothing, and options whose default changed. It sits with the
[flags' pages](../flags/index.md) and the [index of codes](../codes.md),
which say what changed flag by flag and code by code, and link to the
chapters.
