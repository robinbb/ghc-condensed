import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- j[n].
main = cabalTest $
  fails $ cabal "check" []
