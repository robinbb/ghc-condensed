import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- #9331, guard PackageInfo functionality behind 3.12: make it a
-- build failure.
main = cabalTest $ do
  withProjectFile "cabal.project" $ do
    fails $ cabal "v2-build" ["pkg"]

