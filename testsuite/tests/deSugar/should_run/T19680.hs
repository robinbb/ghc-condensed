module Main where

import Data.Eq ((==))
import Prelude (fromInteger, negate)

import Data.Function (($))
import System.IO (IO, print)
import Prelude (Integer)

main :: IO ()
main = do
    let x = -1 :: Integer
    print $ case x of
        1  -> "1"
        -1 -> "-1"
        _  -> "other"
