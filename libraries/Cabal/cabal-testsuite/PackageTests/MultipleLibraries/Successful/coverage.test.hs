import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $ do
    -- #8609
    void $ expectBroken 8609 $
      cabal' "v2-test" ["--enable-coverage", "all"]

    return ()
