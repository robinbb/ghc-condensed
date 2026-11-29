import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest $ recordMode DoNotRecord $ do
    res <- cabal' "test" ["all"]
    assertOutputContains "No duplicate environment variables found" res
