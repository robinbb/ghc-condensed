import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
import qualified System.Process as Process

main =
  cabalTest $ do
    _res <- cabalWithStdin "v2-build" ["all"] ""
    exe_path <- withPlan $ planExePath "setup-test" "cabal-aaaa"
    env <- getTestEnv
    let new_env = (("OTHER_VAR", Just "is set") : (testEnvironment env))
    withEnv new_env $ addToPath (takeDirectory exe_path) $ do
      res <- cabal_raw_action ["aaaa"] (\h -> () <$ Process.waitForProcess h)
      assertOutputContains "cabal-install" res
      assertOutputContains "is set" res


cabal_raw_action :: [String] -> (Process.ProcessHandle -> IO ()) -> TestM Result
cabal_raw_action args action = do
    configured_prog <- requireProgramM cabalProgram
    env <- getTestEnv
    r <- liftIO $ runAction (testVerbosity env)
                 (Just $ testCurrentDir env)
                 (testEnvironment env)
                 (programPath configured_prog)
                 args
                 Nothing
                 action
    recordLog r
    requireSuccess r
