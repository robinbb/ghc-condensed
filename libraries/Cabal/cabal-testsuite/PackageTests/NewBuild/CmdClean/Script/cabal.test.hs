import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest . void $ do
    void $ cabal' "v2-build" ["script.hs"]
    void $ cabal' "v2-clean" ["script.hs"]

    env <- getTestEnv
    cacheDir <- getScriptCacheDirectory (testCurrentDir env </> "script.hs")

    shouldDirectoryNotExist cacheDir
    shouldDirectoryNotExist (testDistDir env)
