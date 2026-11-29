{-# LANGUAGE GADTs #-}

module ShouldCompile where

import Data.Bool (Bool(True))
import Data.Eq (Eq)

-- Checks for bindInstsOfPatId
f :: (forall a. Eq a => a -> a) -> Bool
f g = g True