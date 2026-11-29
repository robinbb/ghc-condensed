import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Exit (exitWith, ExitCode(ExitFailure))

main = exitWith $ ExitFailure 42

