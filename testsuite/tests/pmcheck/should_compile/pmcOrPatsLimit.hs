{-# LANGUAGE OrPatterns #-}

-- The or-pattern explosion that GHC throttled (it was pmcOrPats's careful):
-- in this compiler a match over -fmax-pmcheck-models is an error.
module PmcOrPatsLimit where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Ord (Ordering(EQ, GT, LT))
import Data.Int (Int)

careful :: Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Bool -> Int
careful (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) False = 1
careful (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) True  = 2
careful EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      _     = 3
