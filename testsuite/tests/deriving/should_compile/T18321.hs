{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TemplateHaskell #-}
module T18321 where

import Data.Bool (Bool)
import Control.Monad (Monad(return))
import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Enum (Enum)
import Data.Int (Int)

import Data.Ix

data T = MkT deriving (Eq, Ord, Ix)
$(return [])
deriving instance Enum T

data S a = MkS
deriving instance Enum (S Int)
$(return [])
deriving instance Enum (S Bool)
