module T16569 where

import Data.Int (Int)
import System.IO (IO, putStrLn)
import Prelude (undefined)

main :: IO ()
main = putStrLn (case (undefined :: Int) of _ -> undefined)
