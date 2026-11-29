import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No build-type specified.
main = cabalTest $
  fails $ cabal "check" []
