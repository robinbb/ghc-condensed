{-# LANGUAGE PackageImports #-}

module M
  ( module Export
  , cmp
  ) where

import Data.Bool (Bool)
import Data.Ord (Ord((<=)))

import "a" M as Export

cmp :: T -> T -> Bool
cmp x y = x <= y
