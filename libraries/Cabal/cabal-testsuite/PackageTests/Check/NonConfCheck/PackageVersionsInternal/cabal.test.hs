import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Unbounded (top) base with internal dependency: no warn, no error.
main = cabalTest $
  cabal "check" []
