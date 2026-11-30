module Main where

import Data.Eq ((==))
import Prelude (fromRational, negate)

import Data.Function (($))
import Data.Ratio (Rational)
import System.IO (IO, print)

main :: IO ()
main = do
    let x = -1e3 :: Rational
    print $ case x of
        1e3  -> "1"
        -1e3 -> "-1"
        _  -> "other"

