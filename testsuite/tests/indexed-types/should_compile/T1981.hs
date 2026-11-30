{-# OPTIONS_GHC -XTypeFamilies #-}

module ShouldCompile where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (seq)

type family T a

f :: a -> T a -> Int
f p x = x `seq` 3
