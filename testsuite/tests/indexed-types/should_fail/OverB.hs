
module OverB
where
import Prelude
import OverA (C, D)

data instance C [Int] [_] = CListList2

type instance D [Int] [_] = Int