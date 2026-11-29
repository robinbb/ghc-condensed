
{-# LANGUAGE ImplicitParams, ImpredicativeTypes #-}

module T20654a where

import Data.Int (Int)

foo :: (?poly :: forall a. a -> a) => Int -> Int
foo x = ?poly x
