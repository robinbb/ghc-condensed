import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupAndCabalTest $ do
    skipIfAllCabalVersion "< 2.2"
    setup_build ["--enable-tests"]
    fails $ setup "test" []
