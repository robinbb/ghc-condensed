module Test where


import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (concat)
import Data.Function (($))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

qqqq :: [String]
qqqq = (show (1 :: Int) :) $ ["2"]

main :: IO ()
main = do
  putStrLn "abc"
  putStrLn $ concat qqqq
