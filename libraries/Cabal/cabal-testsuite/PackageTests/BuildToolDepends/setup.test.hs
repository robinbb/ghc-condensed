import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test build-tool-depends between two packages
main = cabalTest $ do
    cabal "v2-build" ["client"]
