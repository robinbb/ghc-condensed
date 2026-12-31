
module OverIndirectThisModB
where
import Prelude
import OverIndirectThisModA (C, D)

data instance C [Int] [_] = CListList2

type instance D [Int] [_] = Int
