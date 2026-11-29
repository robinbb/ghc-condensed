import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest $ do
    skipIfNoSharedLibraries
    res <- cabal' "v2-run" ["demo"]
    assertOutputContains "= Post common block elimination =" res
    assertOutputContains "In Box we have 0x" res
