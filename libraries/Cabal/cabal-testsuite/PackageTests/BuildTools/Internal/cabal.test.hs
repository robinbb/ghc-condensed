import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test leacy `build-tools` dependency on internal library
main = cabalTest $ do
    cabal "v2-build" ["foo", "hello-world"]
