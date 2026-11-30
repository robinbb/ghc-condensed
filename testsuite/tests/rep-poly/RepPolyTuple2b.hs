{-# LANGUAGE MagicHash #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE UnboxedTuples #-}

module Main where

import Prelude (fromRational)

import Data.List ((++))
import Data.Function (($))
import Text.Show (Show(show))
import System.IO (IO, print)
import Prelude (Floating(cos, (**)))

import GHC.Exts

type RR :: RuntimeRep
type family RR where { RR = FloatRep }
type F :: TYPE RR
type family F where { F = Float# }

{-# NOINLINE expensive #-}
expensive :: Float -> Float
expensive x = cos x ** 0.5

{-# NOINLINE tup #-}
tup :: Float -> F -> (# Float, F #)
tup x = (# , #) @LiftedRep (expensive x)

showTup (# x, y #) = show x ++ " " ++ show (F# y)

main :: IO ()
main = print $ showTup (tup 5.0 3.0#)
