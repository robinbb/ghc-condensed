import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- NONE license.
main = cabalTest $
  fails $ cabal "check" []
