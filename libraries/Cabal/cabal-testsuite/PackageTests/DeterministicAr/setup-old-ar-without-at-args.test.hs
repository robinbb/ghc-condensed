
import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

import Test.Cabal.CheckArMetadata

-- Test that setup deterministically generates object archives
main = setupAndCabalTest $ do
    setup_build ["--disable-response-files"]
    dist_dir <- fmap testDistDir getTestEnv
    lbi <- getLocalBuildInfoM
    liftIO $ checkMetadata lbi (dist_dir </> "build")
