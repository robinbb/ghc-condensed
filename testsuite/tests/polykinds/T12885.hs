{-# LANGUAGE TypeFamilies, ConstraintKinds  #-}

module Foo where

import Data.Eq (Eq((==)))
import Text.Show (Show)

import GHC.Exts

f :: F [a] => a -> Bool
f x = x == x

type family F a :: Constraint
type instance F [a] = (Show a, (Show a, (Show a, (Show a, (Show a,
                       Show a, (Show a, (Show a, (Show a, (Show a, Eq a)))))))))
