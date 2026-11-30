{-# LANGUAGE TypeFamilies, ConstraintKinds, GADTs #-}

module Main where

import Prelude (fromInteger)

import Data.Bool (Bool)
import Data.Ord (Ord((>)))
import Data.Int (Int)
import System.IO (print)

-- Here we abstract over a *constraint*!
-- T :: Constraint -> *

data T a where
  MkT :: a => T a

f :: T (Ord x) -> x -> Bool
f MkT x = x > x

g :: T (Ord Int)
g = MkT

main = print (f g 4)
