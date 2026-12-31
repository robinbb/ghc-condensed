
module OverDirectThisModB
where
import Prelude
import OverDirectThisModA (C, D)

data instance C [Int] [_] = CListList2

type instance D [Int] [_] = Int
