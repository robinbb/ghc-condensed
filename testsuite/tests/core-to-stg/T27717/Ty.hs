{-# LANGUAGE UndecidableSuperClasses #-}
module Ty where

import Data.Int (Int)

data T a = MkT a

class CB a => CA a where
  opA :: a -> Int

class CA a => CB a where
  opB :: a -> Int
