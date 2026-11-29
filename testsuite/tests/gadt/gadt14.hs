{-# LANGUAGE GADTs #-}

-- Check that trailing parens are ok in data con signatures

module ShouldCompile where

import Data.Int (Int)

data T where
   MkT :: Int -> (Int -> T)
