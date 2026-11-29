import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
import Control.Monad ( (>=>) )
import System.Exit (ExitCode(ExitFailure))
main = cabalTest $
    fails (cabal' "v2-run" ["foo"]) >>= assertExitCode (ExitFailure 42)

