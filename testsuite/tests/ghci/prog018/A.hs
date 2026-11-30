{-# OPTIONS_GHC -Wincomplete-patterns -Wunused-matches #-}
module A where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Int (Int)

incompletePattern :: Int -> Int
incompletePattern 0 = 0

unusedMatches :: Int -> Int
unusedMatches x = 0
