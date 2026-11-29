{-# LANGUAGE GADTs, StandaloneDeriving #-}

module T3012 where

import Data.Bool (Bool)
import Data.Int (Int)
import Text.Show (Show)

data T a where
    Foo :: T Int
    Bar :: T Bool

deriving instance Show (T a)

