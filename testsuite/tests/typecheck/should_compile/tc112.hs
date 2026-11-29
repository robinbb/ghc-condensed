{-# LANGUAGE FunctionalDependencies #-}

-- !!! Functional dependencies
-- This broke an early impl of functional dependencies
-- (complaint about ambiguity)

module ShouldCompile where

import Data.Bool (Bool)
import Data.Eq (Eq((==)))

class C a b | a -> b where f :: a -> b

g :: (C a b, Eq b) => a -> Bool
g x = f x == f x
