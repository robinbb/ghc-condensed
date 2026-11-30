module T27749 where

import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Int (Int)
import Prelude (Num((+)))

select :: Maybe Int -> (Int -> Int) -> Int
select m k = case m of { Nothing -> 0; Just x -> k x }
{-# INLINE select #-}

ordering :: Maybe Int -> Int -> Int
ordering m b = select m (\x -> x + b)
{-# OPAQUE ordering #-}
