import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Directory (removePathForcibly)
import Test.Cabal.Prelude

-- Test that `cabal haddock --haddock-output-dir` works from the config file.
main = cabalTest . withRepo "repo" $ do
  testDir <- testCurrentDir <$> getTestEnv
  let docsDir = testDir </> "docs"
  liftIO (removePathForcibly docsDir)
  _r <- cabal' "haddock" ["A"]
  assertFindInFile "A minimal test package for testing haddock." (docsDir </> "A" </> "index.html")
