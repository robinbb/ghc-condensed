import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Uknown extension.
main = cabalTest $
  fails $ cabal "check" []
