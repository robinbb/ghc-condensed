import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Dubious AllRightsReserved.
main = cabalTest $
  cabal "check" []
