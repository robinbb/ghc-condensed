import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = setupAndCabalTest $ do
    setup_build ["--enable-tests"]
    setup "test" ["--show-details=streaming"]
