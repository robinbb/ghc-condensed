import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Uknown compiler in `tested-with`.
main = cabalTest $
  fails $ cabal "check" []
