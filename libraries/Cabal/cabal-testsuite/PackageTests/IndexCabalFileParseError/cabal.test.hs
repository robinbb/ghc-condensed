import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest $ withRepoNoUpdate "repo" $ do
    fails $ cabal "v2-update" []
