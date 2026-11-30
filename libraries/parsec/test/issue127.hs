-- this should run in constant memory
module Main (main) where
  
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (($))
import Control.Monad (Monad(return, (>>=)))
import Text.Read (read)
import System.IO (IO, print)

import Text.Parsec
import System.Environment (getArgs)
import Control.Monad (replicateM_)

main :: IO ()
main = do
  n <- getArgs >>= \args -> return $ case args of
      arg : _ -> read arg
      _       -> 1000000

  print $ runParser (replicateM_ n $ return ()) () "test" ""
