module T23270 where

import Prelude (fromInteger)
import Prelude (error)

import Data.Maybe (Maybe(Nothing))
import Data.Int (Int)

f :: Maybe a -> Int
f x = case x of Nothing -> 0
                _ -> error "f: unexpected value"
