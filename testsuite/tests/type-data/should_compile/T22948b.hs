{-# LANGUAGE TypeData #-}
module T22948b where

import Prelude

type data T a where
  A :: T Int

f :: T a -> ()
f !_x = ()
