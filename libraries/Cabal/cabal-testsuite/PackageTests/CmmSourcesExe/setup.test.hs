import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = setupTest $ do
    skipUnlessGhcVersion ">= 7.8"
    setup "configure" []
    res <- setup' "build" []
    assertOutputContains "= Post common block elimination =" res
