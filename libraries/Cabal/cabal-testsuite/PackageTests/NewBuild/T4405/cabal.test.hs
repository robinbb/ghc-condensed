import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $ do
    cabal "v2-build" ["q"]
    cabal "v2-build" ["q"]
