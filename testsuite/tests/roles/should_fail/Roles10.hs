{-# LANGUAGE GeneralizedNewtypeDeriving, TypeFamilies #-}

module Roles10 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Ord (Ord((>)))
import Data.Int (Int)

type family F a
type instance F Int = Bool
type instance F Age = Char

class C a where
  meth :: a -> F a

instance C Int where
  meth = (> 0)

newtype Age = MkAge Int
  deriving C