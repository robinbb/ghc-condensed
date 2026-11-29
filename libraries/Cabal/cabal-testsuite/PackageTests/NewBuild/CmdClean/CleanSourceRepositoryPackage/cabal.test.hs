import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest $ withProjectFile "cabal.project" $ do
    void $ cabal' "build" ["--dry-run"]
    void $ cabal' "clean" []
