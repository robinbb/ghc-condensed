module T6056a where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (otherwise)
import Data.Ord (Ord((<)))

smallerAndRest :: Ord a => a -> [a] -> (Maybe a, [a])
smallerAndRest x [] = (Nothing, [])
smallerAndRest x (y:ys) | y < x = (Just y, ys)
                        | otherwise = smallerAndRest x ys

{-# INLINABLE smallerAndRest #-}
