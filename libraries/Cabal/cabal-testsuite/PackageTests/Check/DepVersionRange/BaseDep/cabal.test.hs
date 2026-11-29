import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Unbounded (top) base.
main = cabalTest $
  fails $ cabal "check" []
