import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

import System.Environment

-- Test PATH-munging
main = setupAndCabalTest $ do
    path <- liftIO $ getEnv "PATH"
    cwd <- testCurrentDir <$> getTestEnv
    _r <- withEnv [("PATH", Just $ cwd ++ ":" ++ path)] $ setup_build []
    runExe' "hello-world" []
        >>= assertOutputContains "1111"
