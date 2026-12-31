
-- Check that trailing parens are ok in data con signatures

module ShouldCompile where

import Prelude

data T where
   MkT :: Int -> (Int -> T)
