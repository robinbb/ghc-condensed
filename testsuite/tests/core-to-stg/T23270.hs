module T23270 where

import Prelude (fromInteger)

import Data.Maybe (Maybe(Nothing))
import Data.Int (Int)

f :: Maybe a -> Int
f x = case x of Nothing -> 0
