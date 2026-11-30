module Main (main) where

import Prelude (fromInteger, negate)

import Data.Function (($))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Integral(toInteger))

import Data.Bits
import Data.Word

main :: IO ()
main = print $ toInteger (shiftL 1 hm :: Word64)
            == toInteger (shiftL 1 hm :: Word64)

hm :: Int
hm = -1
{-# NOINLINE hm #-}

