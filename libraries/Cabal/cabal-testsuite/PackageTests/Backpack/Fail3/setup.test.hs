import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupAndCabalTest $ do
    skipUnlessGhcVersion ">= 8.1"
    r <- fails $ setup' "configure" []
    assertOutputContains "UnfilledSig" r
    assertOutputContains "brought into scope by" r
    return ()
