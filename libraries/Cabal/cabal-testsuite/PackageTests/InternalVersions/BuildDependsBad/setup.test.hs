import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test impossible version bound on internal build-tools deps
main = setupAndCabalTest $ do
    assertOutputContains "impossible version range"
        =<< fails (setup' "configure" [])
