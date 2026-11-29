import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

import System.Directory
import System.FilePath

main = setupTest . recordMode DoNotRecord $ do
    workDir <- fmap testWorkDir getTestEnv
    setup "configure" []
    setup "build" []
    liftIO $ removeDirectoryRecursive $ workDir </> "work" </> "dist" </> "build"
    setup "haddock" []
