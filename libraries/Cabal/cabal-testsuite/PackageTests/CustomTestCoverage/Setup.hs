import Prelude  -- prelude-imports: no dump; list the names by hand
import Distribution.Simple
import System.IO
main = hPutStrLn stderr "ThisIsCustomYeah" >> defaultMain
