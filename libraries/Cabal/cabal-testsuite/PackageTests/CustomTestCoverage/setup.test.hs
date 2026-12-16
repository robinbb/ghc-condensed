import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupTest $ do
  skipIfGhcVersion "== 7.8.4"
  recordMode DoNotRecord $ do
    setup' "configure" ["--enable-tests", "--enable-coverage"] >>= assertOutputContains "ThisIsCustomYeah"
    void $ setup' "build"     []
    setup' "test"      [] >>= assertOutputContains "Package coverage report written to"
