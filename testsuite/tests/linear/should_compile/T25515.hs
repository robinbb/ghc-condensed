{-# LANGUAGE LinearTypes #-}

module T25515 where

import Data.Int (Int)

data C = MkC { unc :: Int }

f :: Int %1 -> C
f x = MkC { unc = x }
