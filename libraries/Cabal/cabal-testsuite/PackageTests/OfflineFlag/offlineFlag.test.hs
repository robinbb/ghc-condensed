import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main =
  cabalTest $ withShorterPathForNewBuildStore $ do
    skipUnlessGhcVersion ">= 8.1"
    withProjectFile "cabal.repo.project" $ do
      withRepo "repo" $ do
        fails $ cabal "v2-build" ["current", "--offline"]
        cabal "v2-build" ["current"]
        cabal "v2-build" ["current", "--offline"]
