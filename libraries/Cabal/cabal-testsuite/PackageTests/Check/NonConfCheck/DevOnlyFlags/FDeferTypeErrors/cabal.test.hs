import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- -fdefer-type-errors
main = cabalTest $
  fails $ cabal "check" []
