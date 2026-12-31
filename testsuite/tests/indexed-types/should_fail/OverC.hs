
module OverC
where
import Prelude
import OverA (C, D)

data instance C [_] [Int] = C9ListList

type instance D [_] [Int] = Char
