import Prelude  -- prelude-imports: no dump; list the names by hand
import CabalMessage (message)
import System.Exit
import System.IO

main = hPutStrLn stderr message >> exitFailure
