{-# LANGUAGE TypeFamilies #-}

module OverB
where
import Data.Int (Int)
import OverA (C, D)

data instance C [Int] [a] = CListList2

type instance D [Int] [a] = Int