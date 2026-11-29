import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No version.
main = cabalTest $
  fails $ cabal "check" []
