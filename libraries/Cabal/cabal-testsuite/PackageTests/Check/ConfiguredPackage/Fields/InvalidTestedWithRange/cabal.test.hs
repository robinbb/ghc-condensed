import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Invalid `tested-with` range.
main = cabalTest $
  fails $ cabal "check" []
