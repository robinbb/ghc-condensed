{-# LANGUAGE TypeFamilies #-}

module OverC
where
import Data.Char (Char)
import Data.Int (Int)
import OverA (C, D)

data instance C [_] [Int] = C9ListList

type instance D [_] [Int] = Char
