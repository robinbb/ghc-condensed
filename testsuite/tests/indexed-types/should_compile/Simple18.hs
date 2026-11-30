{-# LANGUAGE TypeFamilies #-}

module Simple18 where

import Prelude (fromInteger)

import Data.Int (Int)

type family F a

type instance F Int = [Int]

foo :: F Int
foo = [1]