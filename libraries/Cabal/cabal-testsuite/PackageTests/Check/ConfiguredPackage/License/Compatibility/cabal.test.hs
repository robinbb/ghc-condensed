import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Compatibility w/ ≤1.4.
main = cabalTest $
  fails $ cabal "check" []
