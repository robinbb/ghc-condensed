import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Exit
import System.IO

main = hPutStrLn stderr "My custom Setup" >> exitFailure
