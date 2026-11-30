module T27314 where

import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Int (Int)

data Box = Box { unBox :: Maybe Int }

f :: Box -> Int
f b = case unBox b of
  Nothing -> 0
  Just _  -> let Just x = unBox b in x
