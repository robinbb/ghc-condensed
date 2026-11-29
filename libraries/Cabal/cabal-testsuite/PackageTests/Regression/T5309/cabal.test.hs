import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $ do
    expectBrokenIfWindowsCIAndGhc ">= 9.4" 10189 $ do
      cabal "v2-build" ["all"]
      cabal "v2-test"  ["all"]
      cabal "v2-bench" ["all"]
