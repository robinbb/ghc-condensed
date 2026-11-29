

module ShouldCompile where

import Data.Ord (Ord)

newtype Swizzle = MkSwizzle (forall a. Ord a => [a] -> [a])

