# Tutorial to-do

The gaps that the test port of 2026-12-23 found (hscolour 1.25 and
language-c 0.10.2) are all fixed.

## Gaps from the test port of 2026-12-26

Two packages outside the corpus, polyparse 1.13.1 and lens-family-core
2.1.3, were each ported by an agent that had only the built tutorial.
Both built with the fork, with no errors and no warnings, and both
behaved as their GHC builds did on every input tested. The agents'
reports were kept only in a temporary directory, so what they met is
recorded here. The items are in the order in which to fix them; the ones
about Prelude import lists come last.

1. **The method's practical details.** Both agents met all three.
   - What the dump writes: one item per line, in GHC's order, in forms
     such as `Monad(..)`, `Semigroup(..)` and `Either(..)`. "The dump's
     line" is misleading: the agents reflowed the lists with scripts. Say
     that the layout is free and that the items are what count, and
     consider a small script.
   - Step 3: `-dumpdir DIR` fails with a `withFile` error for each module
     unless DIR exists. Add `mkdir -p DIR`.
   - Step 2: "the component's options" should be a full command line for
     a cabal component. It should give the `default-language` (the
     agents passed `-XHaskell2010`), the `ghc-options` (`-Wall`),
     `-XCPP` and the CPP options, the source directories, and a
     `-package` flag for each dependency. It should also say that naming
     a package that no module uses is itself an error (GHC-42258).
