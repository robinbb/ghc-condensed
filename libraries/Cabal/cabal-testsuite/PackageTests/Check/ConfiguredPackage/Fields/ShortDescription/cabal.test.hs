import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Description should be longer than synopsis.
main = cabalTest $
  cabal "check" []
