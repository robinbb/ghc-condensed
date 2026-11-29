import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = do
    skipIfJavaScript
    cabalTest $ do
        -- Ensure the field `js-sources` does not raise issues
        res <- cabal' "v2-run" ["demo"]
        assertOutputContains "Hello Not JS!" res
