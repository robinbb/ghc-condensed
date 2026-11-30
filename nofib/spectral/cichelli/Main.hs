module Main where

import Control.Monad (fail, (>>=))
import Prelude (fromInteger)

import Data.Function ((.))
import Control.Monad (mapM_)
import Text.Read (read)
import System.IO (putStr)

import Prog (prog)
import System.Environment

main = do
    (n:_) <- getArgs
    mapM_ (putStr . prog) [1..read n]
