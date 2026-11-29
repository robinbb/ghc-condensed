import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test if detailed-0.9 builds correctly
main = setupAndCabalTest $ do
    skipIfAllCabalVersion "< 1.20"
    setup_build ["--enable-tests"]
