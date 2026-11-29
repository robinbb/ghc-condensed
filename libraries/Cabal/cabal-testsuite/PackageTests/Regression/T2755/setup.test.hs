import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupAndCabalTest $ do
    setup "configure" ["--enable-tests"]
    setup "test" []
