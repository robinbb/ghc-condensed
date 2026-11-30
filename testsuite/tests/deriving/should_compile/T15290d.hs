{-# LANGUAGE GeneralizedNewtypeDeriving #-}
module T15290d where

import Prelude (fromInteger)

import Data.Int (Int)

class C a where
  c :: Int -> forall b. b -> a

instance C Int where
  c _ _ = 42

newtype Age = MkAge Int
  deriving C
