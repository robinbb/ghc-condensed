import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Unknown OS name.
main = cabalTest $
  fails $ cabal "check" []
