import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Environment
main = do 
 [_,inf,outf] <- getArgs
 s <- readFile inf
 writeFile outf ("{-# LANGUAGE TypeData #-}\n" ++ s)
