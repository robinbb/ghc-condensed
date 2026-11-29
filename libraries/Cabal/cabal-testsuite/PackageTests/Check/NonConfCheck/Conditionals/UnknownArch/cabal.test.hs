import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Uknown arch name.
main = cabalTest $
  fails $ cabal "check" []
