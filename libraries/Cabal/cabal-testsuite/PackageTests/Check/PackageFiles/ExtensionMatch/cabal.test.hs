import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Partial extension match & <2.4.
main = cabalTest $
  fails $ cabal "check" []
