{-# LANGUAGE StandaloneDeriving, GeneralizedNewtypeDeriving #-}

module ShouldCompile where

import Data.Eq (Eq)
import Data.Int (Int)
import Text.Show (Show)
import Prelude (Num)

data T a  = T1 a | T2
newtype N = MkN Int

deriving instance Eq a => Eq (T a)
deriving instance Num N
deriving instance Eq N
deriving instance Show N
