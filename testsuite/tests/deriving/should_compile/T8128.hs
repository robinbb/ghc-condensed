{-# LANGUAGE StandaloneDeriving #-}

module T8128 where

import Prelude

data T a where
  MkT1 :: T Int
  MkT2 :: Bool -> T Bool

deriving instance Show (T Int)
