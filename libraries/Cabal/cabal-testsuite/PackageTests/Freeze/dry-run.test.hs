import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $ do
    withRepo "repo" $ do
        recordMode DoNotRecord $ cabal "v1-freeze" ["--dry-run"]
        cwd <- fmap testCurrentDir getTestEnv
        shouldNotExist (cwd </> "cabal.config")
