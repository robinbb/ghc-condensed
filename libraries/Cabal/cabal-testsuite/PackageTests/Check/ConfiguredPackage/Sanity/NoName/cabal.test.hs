import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No package name.
main = cabalTest $
  fails $ cabal "check" []
