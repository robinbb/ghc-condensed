import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $ withRepo "repo" $ do
  cabal "v2-run" [ "some-exe" ]
