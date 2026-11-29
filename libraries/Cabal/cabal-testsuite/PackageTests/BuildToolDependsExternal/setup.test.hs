import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test build-tool-depends isn't influenced by PATH
main = cabalTest $ do
    env <- getTestEnv
    addToPath (testTmpDir env </> "scripts/") $ cabal "v2-build" ["client"]
