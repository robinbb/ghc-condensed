# Tutorial to-do

The gaps that the test ports of 2026-12-23 (hscolour 1.25 and language-c
0.10.2) and of 2026-12-26 (polyparse 1.13.1 and lens-family-core 2.1.3)
found are all fixed.

## Gaps from the test port of 2026-12-28

Two packages outside the corpus, dsp 0.2.5.2 (numeric; without its module
Numeric.Random.Distribution.Poisson, which needs the random package) and
uulib 0.9.25, were each ported by an agent that had only the built tutorial.
Both build with the fork, with no errors and no warnings. A driver for each,
run against the port and against the GHC build, printed the same: 120 lines
and 8 data files for dsp, 212 lines for uulib. The reports were kept only in
a temporary directory, so what they met is recorded here, in the order in
which to fix it. Items 1 to 6 were checked with both compilers.

1. **Syntax, "Negation and subtraction": at `Complex`, `*`, `/` and
   negative literals change a result without a report.** The page says that
   `*` and `/` are exempt because both readings give the same product or
   quotient, and that only Data.Fixed's literals change. Both are true of
   `Double` and false of `Complex Double`, where the sign of a zero differs:

   | Expression, with `z = 3 :+ 0` | GHC                 | ghc-condensed     |
   | ----------------------------- | ------------------- | ----------------- |
   | `-2`                          | `(-2.0) :+ (-0.0)`  | `(-2.0) :+ 0.0`   |
   | `-z / 2`                      | `(-1.5) :+ (-0.0)`  | `(-1.5) :+ 0.0`   |
   | `phase (-2)`                  | -3.141592653589793  | 3.141592653589793 |

   Of 256 products over zeros of both signs and two other numbers, 150
   differ, and 86 of the quotients. A polymorphic function (`Num a`,
   `Floating a`) has the same trouble when it is used at `Complex`. In dsp,
   the reading that the page allows gives other zeros in `levinson`,
   `arma_mywe` and `ar_burg`.
   - Restrict the exemption to real types, and put complex literals beside
     Data.Fixed's.
   - Give the rewrites, `-(z / w)` and `negate 2`, each with an example that
     prints a phase, and say how to search: the signatures that name
     `Complex`, or `Num`, `Fractional` or `Floating` alone.
   - The fork's Note [Negation and tighter operators] and the message of
     218c0c5183 make the same claim. That is for `master` to decide.

2. **The same section: a negated function application, `-f x`, is
   missing.** `-log x / 2` is `(-log) x / 2` in the fork, and the error is
   `GHC-39999`, "No instance for ‘Num (Double -> Double)’ arising from a use
   of syntactic negation". It was dsp's commonest negation error: 12 places
   in 8 modules. The rewrite is `-(log x / 2)`.
   - Add the row to the table of forms, an example, and negation to the
     description of `GHC-39999` in `codes.yaml`.
   - `1 -(x / 2)`, with a literal on the left, gives `GHC-39999` too, where
     the page promises `GHC-83865` or `GHC-76037`.

3. **"A negation before a tighter operator": where the brackets go.** For
   `-r!1 / r!0` the page says to put them around the whole operand. Both
   `-(r!1) / r!0` and `-(r!1 / r!0)` compile, and only the second is what
   GHC computes (item 1). Say that they reach to the next operator that
   binds no tighter than `+`, with this example. Add `!` and the package's
   own operators to the list of those to search for.

4. **`GHC-46956` is in no page and not in the index.** With MonoLocalBinds,
   a local function without a signature that is given to a constructor with
   a polymorphic field, or used at an existential type, fails with "would
   escape its scope". uulib needed four such signatures. Types and
   signatures, "Local bindings used at two types", shows only `GHC-83865`.
   Add the example and the code.

5. **Patterns, "Keeping the exact message": a helper for several
   failures.** One of type `String -> a` fails with `GHC-83865` where the
   function returns an unboxed tuple. It needs
   `forall r (a :: TYPE r). String -> a`, with `TYPE` from GHC.Exts; a
   direct `error` or `throw` needs nothing. Say also where such a helper
   goes in a library whose modules have no export lists: into a module of
   its own, listed in `other-modules`, or it joins the interface.

6. **`otherwise ->` as a case alternative.** It binds a variable, so the
   fork reports it as unused, `GHC-40910`, and under a whole Prelude import
   as shadowing too. The table in "Reports that the whole import causes"
   then advises hiding the name, which breaks the module's guards. The
   rewrite is `_ ->`. Show it under unused pattern variables, and name the
   exception at that table.

7. **The silent changes have no list.** They stand in the chapters on
   syntax, types, library, `do` notation and patterns, and both agents
   searched all pages for them. Give Porting a section that lists each, with
   its search and a link. For constants that are computed again at each use,
   the search is `-Wmissing-local-signatures`, which the page on types does
   not say.

8. **Imports, "A package without Prelude imports": details.**
   - `-fkeep-going` does not help while a module's head has a fault: a tab
     in one export list hid the errors of dsp's 82 other modules. Say to
     expand the tabs of the whole package first.
   - There is no script to expand tabs (1,320 in dsp) or to insert the whole
     `import Prelude`, though the first has traps that the page names.
   - `PreludeLists.hs` says of a literate module that it "has no whole
     import of the Prelude", which is not true of the file.
   - The dumped list can name an item that another import gives. Beside
     `import GHC.Exts (Int (..))` it still lists `Int`, and the fork then
     reports it, `GHC-38856`. The page says this of Alex and Happy files
     only.
   - A Prelude import that is already under CPP: a port for the fork alone
     can drop the conditional.

9. **Library changes: `head` and `tail` in a pipeline or a loop.** Minor.
   `map head . takeWhile (not . null)` became `mapMaybe listToMaybe`, which
   needs no message. No example shows the shape.
