import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- no z-prefixed package names
main = cabalTest $
  fails $ cabal "check" []
