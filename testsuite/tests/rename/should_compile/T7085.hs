{-# OPTIONS_GHC -fwarn-unused-binds #-}

module ShouldFail where

import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Int (Int)
import Prelude (Num((+)))

foo :: Int -> Int
foo n = n + 1
   where
     Nothing = Just n
