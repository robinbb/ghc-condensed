module T5252a( S(..), T(..) ) where

import Data.Int (Int)

data T = MkT Int Int

data S = MkS {-# UNPACK #-}!T Int
