module T26330 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Data.Function (id)
import Data.Int (Int)

woo :: Bool -> Int
woo _ = 3
wam :: Int -> Int
wam x = x

f :: Int -> Int
f x = woo (wam (id (id (id (id (id (id (id (id (id (id (id (id (id x))))))))))))))

