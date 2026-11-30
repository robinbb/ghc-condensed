{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE UnboxedSums #-}
-- Essentially the same as TH_repUnboxedTuples, but for unboxed sums
module Main where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Control.Monad (Monad(return))
import Data.Int (Int)
import Data.String (String)
import System.IO (IO, print)

import Language.Haskell.TH

main :: IO ()
main = case bar () of
       (# a |   #) -> print a
       (#   | b #) -> print b

bar :: () -> (# String | Int #)
bar () = $( do e <- [| case (# 'b' | #) of
                        (# 'a' |   #) -> (# "One"   |   #)
                        (# 'b' |   #) -> (#         | 2 #)
                        (# _   |   #) -> (# "Three" |   #)
                        (#     | _ #) -> (#         | 4 #)
                     |]
               return e )
