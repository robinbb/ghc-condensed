module DoExpansion3 where


import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger)

import Data.Maybe (Maybe(Just))
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Data.String (String)
import System.IO (IO, getChar, putStrLn)
import Prelude (Num((+)))

-- make sure all the (>>=) expansion works okay

getVal :: Int -> IO String
getVal _ = return "x"

gggg1, gggg2, gggg3, gggg4, gggg5 :: IO Int


gggg1 = do let x = 1
           let _y = 2
           putStrLn x -- should error here
           return (x + 1)

gggg2 = do let x = 1
               _y = getChar 2  -- should error here
               _z = 3
           return x

gggg3 = do x <- getChar
           let y = 2
           _z <- getChar
           return (x + y) -- should error here

gggg4 = do Just x <- getChar -- should error here
           return x

gggg5 = do
  let _z :: Int = 3
  let a = 1
  putStrLn $ a + ""
