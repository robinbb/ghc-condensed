{-# LANGUAGE TypeFamilies #-}

module OverB
where
import Data.Int (Int)
import OverA (C, D)

data instance C [Int] [_] = CListList2

type instance D [Int] [_] = Int