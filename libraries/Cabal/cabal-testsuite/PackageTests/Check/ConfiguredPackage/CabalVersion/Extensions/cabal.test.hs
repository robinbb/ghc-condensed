import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `extensions` deprecated.
main = cabalTest $
  fails $ cabal "check" []
