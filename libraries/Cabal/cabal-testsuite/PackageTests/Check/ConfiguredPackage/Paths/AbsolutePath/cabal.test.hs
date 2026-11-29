import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Absolute path.
main = cabalTest $
  fails $ cabal "check" []
