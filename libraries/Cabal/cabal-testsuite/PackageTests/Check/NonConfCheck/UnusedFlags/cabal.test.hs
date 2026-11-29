import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Unused flag.
main = cabalTest $
  cabal "check" []
