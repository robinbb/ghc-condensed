{-# LANGUAGE MagicHash #-}

module Main where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((-)))

import GHC.Exts ( Int# )

expensive :: Int -> Int#
expensive 0 = 2#
expensive i = expensive (i-1)

data D = MkD Int# Int

f :: a -> Bool
f _ = False
{-# NOINLINE f #-}

{-# RULES "f/MkD" forall x. f (MkD x) = True #-}

bar :: Bool
bar = f (MkD (expensive 10))

main :: IO ()
main = print bar
