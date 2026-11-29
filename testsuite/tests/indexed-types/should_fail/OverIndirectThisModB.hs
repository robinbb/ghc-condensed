{-# LANGUAGE TypeFamilies #-}

module OverIndirectThisModB
where
import Data.Int (Int)
import OverIndirectThisModA (C, D)

data instance C [Int] [a] = CListList2

type instance D [Int] [a] = Int
