import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No synopsis.
main = cabalTest $
  cabal "check" []
