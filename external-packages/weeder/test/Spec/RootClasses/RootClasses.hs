-- | Test for marking classes as roots
{-# LANGUAGE StandaloneDeriving #-}
module Spec.RootClasses.RootClasses where

import Data.Char (Char)
import Data.Function (const)
import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Enum (Enum)
import Text.Show (Show)

data T = MkT deriving (Eq, Show, Enum)

deriving instance Ord T

data V = MkV

class Bar a where
  bar :: a -> Char

instance Bar V where
  bar = const 'b'
