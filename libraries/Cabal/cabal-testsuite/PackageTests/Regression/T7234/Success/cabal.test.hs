import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $
  -- this should not fail, just warn.
   cabal "v2-build" ["all"]
