{-# LANGUAGE TypeData #-}
module T22948b where

import Data.Int (Int)

type data T a where
  A :: T Int

f :: T a -> ()
f !_x = ()
