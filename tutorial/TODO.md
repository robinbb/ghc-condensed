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

1. **Unused top-level definitions: the rule for exporting is wrong for
   libraries.** Names and bindings, "Unused top-level definitions", says
   to export a definition of a module that is part of a library's
   interface when its export list offers definitions of the same kind.
   This led the polyparse agent to consider exporting `sat`
   (Text.ParserCombinators.HuttonMeijerWallace) and `oldword`
   (Text.Parse). The author had excluded both on purpose: `sat` is
   commented out of the export list (`{-sat,-}`), and `oldword` is the
   superseded version of `word`. Exporting changes the package's API, so
   the agent deleted both instead.
   - Reverse the default: delete an unused definition, and export it only
     when it was clearly meant to be public.
   - Name the signs of a deliberate exclusion: an export item commented
     out, a name such as `old…`, or a comment saying so.
   - Say that exporting changes the package's interface, which a port
     that must keep its API cannot do.
   - Say that the fork reports an unused top-level definition only after
     the module typechecks. The agent fixed an unused variable inside
     `oldword` one round before deleting the whole definition. Looking
     for dead definitions first saves that round.
   - Before rewriting, check how the corpus's ports chose between
     deleting and exporting.

2. **Patterns, "Keeping the exception": no help in keeping a failure's
   exact message.** The polyparse agent had to keep two reachable failure
   paths byte for byte: `'\Q'` reaches an incomplete `mnemonic`, and
   `1e+` with the ByteString `word` reaches an incomplete `case`. It
   measured GHC's message format itself, by running a false `COMPLETE`
   pragma under the fork, and threw `PatternMatchFail` with that text.
   A test program then showed that the messages match the GHC build's.
   - The format is `FILE:SPAN: Non-exhaustive patterns in case`, then a
     newline. Instead of `case` it can say `lambda` or
     `function NAME`. The span is that of the original source: from the
     `case` keyword to the end of its last alternative, or a function's
     whole group of equations. Show this with a checked example whose run
     prints the message.
   - A false `COMPLETE` pragma still shows the format under the fork, but
     only where the fork believes the pragma: over an opaque synonym, or
     over one that views through a function that can fail. Over
     constructors and other transparent synonyms it is an error
     (GHC-50841).
   - Warn that the span ties the message to the original file's layout.
     Keep the message only when a port must not change it, and say how to
     decide whether a failing case can be reached at all.
   - Library changes, too: give the exact message of each removed
     partial function (the agent used `Prelude.init: empty list` from
     memory, and it matched). Say that `displayException` of an
     `ErrorCall` carries no call stack, so only the text matters. The
     chapter's own examples choose new messages, such as
     `"head: empty list"`, that differ from GHC's.

3. **`do` notation, "Discarded results": `_ <- e` is not always `e`.**
   The section says that `_ <- e` and `void e` do the same as the
   original statement. That holds only when the monad's `(>>)` is its
   default: the original statement called `(>>)`, and `_ <- e` calls
   `(>>=)`. The polyparse agent checked that no instance in the package
   defines `(>>)` before making 69 such rewrites. Add a sentence, and
   check with an example: a monad whose `(>>)` differs, and the changed
   output.

4. **Classes and instances: `pure = return` when `Monad` is derived
   through a newtype.** polyparse's Poly.Lazy and Poly.StateLazy derive
   `Monad` by GeneralizedNewtypeDeriving and define `pure f = return f`
   by hand. The rewrite for GHC-50928 moves the body of `return` to
   `pure`, but a derived `return` has no body. The agent wrote
   `pure f = P (pure f)`: `pure` wraps the underlying type's `pure`. Add
   this case with an example.

5. **Library changes: `head`, `tail` and `init` used together.**
   polyparse's `parseList` did
   `if head w == '"' then return (init (tail w)) else fail …`. The chapter
   treats each function alone. The agent combined a pattern match on
   `('"':s)` with `NE.init`. Add one combined example. Check that it
   keeps the behaviour for an empty `w`.

6. **The whole `import Prelude` of the method creates reports that the
   final list does not have.** Imports, "A package without Prelude
   imports", step 1. Both ports met this, and it was their most costly
   gap. While the whole import is in scope, every Prelude name is
   visible, so the fork reports:
   - local bindings named like Prelude exports as shadowing (GHC-63397):
     `pred` (Poly.Parser, Poly.StateParser), `either` (Poly.State,
     Poly.StateText), `exp` and `exponent` (Text.Parse,
     Text.Parse.ByteString). The page for the code says to rename, which
     would be needless. The polyparse agent used a temporary
     `import Prelude hiding (…)`, which the dump then replaced like any
     whole import.
   - a type variable named like a Prelude function as term-variable
     capture (GHC-54201, a warning in the fork's `-Wall`): `null` in
     lens-family-core's `ignored :: Applicative f => null -> s -> f s`.
     The warning went away once the list replaced the whole import.
   - item imports of other modules made redundant (GHC-38856 or
     GHC-66111), because GHC credits a name to the whole import:
     `liftA2` from Control.Applicative in Lens.Family.Stock, and
     `Applicative` and `Alternative` items in HuttonMeijer and
     HuttonMeijerWallace. This one is real: deleting the item is the
     final fix.

   Name the three cases in the method, with the remedy for each: a
   temporary `hiding` clause for the first, nothing for the second, and
   deleting the item for the third. Add cross-references from the
   "Shadowing" section and from the GHC-54201 section. The
   `shadowing-import` example is exactly the case that the method
   creates.

7. **The method's practical details.** Both agents met all three.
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
