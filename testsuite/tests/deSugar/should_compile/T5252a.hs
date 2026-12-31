module T5252a( S(..), T(..) ) where

import Prelude

data T = MkT Int Int

data S = MkS {-# UNPACK #-}!T Int
