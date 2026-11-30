module UnpackedSums7 where

import Prelude (fromInteger)

import Data.Int (Int)

data T = MkT {-# UNPACK #-} !MI

data MI = NoI | JI Int

t = MkT (JI 5)
