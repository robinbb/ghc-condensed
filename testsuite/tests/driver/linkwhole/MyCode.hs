module MyCode
  ( myFunction
  ) where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Prelude (Num((+)))

myFunction :: Int -> IO ()
myFunction i = putStrLn $ "Adding to 20: " ++ show (i + 20)
