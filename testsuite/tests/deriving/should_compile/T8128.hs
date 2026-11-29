{-# LANGUAGE StandaloneDeriving, GADTs #-}

module T8128 where

import Data.Bool (Bool)
import Data.Int (Int)
import Text.Show (Show)

data T a where
  MkT1 :: T Int
  MkT2 :: Bool -> T Bool

deriving instance Show (T Int)
