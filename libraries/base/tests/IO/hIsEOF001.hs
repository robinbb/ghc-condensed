-- !!! hIsEOF (on stdout)

import Control.Monad ((>>=))
import Data.Bool (Bool(False))
import Control.Monad (Monad(return, (>>)))
import System.IO (print, putStrLn)
import System.IO ( hIsEOF, stdout )
import System.IO.Error

main = do
  flg <- hIsEOF stdout `catchIOError` \ _ -> putStrLn "hIsEOF failed" >> return False
  print flg
