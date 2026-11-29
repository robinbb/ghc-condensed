--We check if RTS arguments are properly filtered/passed along
--by outputting them to stdout.

import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Environment

main :: IO ()
main = getArgs >>= putStr . show
