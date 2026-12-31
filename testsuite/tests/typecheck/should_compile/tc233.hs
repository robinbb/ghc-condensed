

module ShouldCompile where

import Prelude

newtype Swizzle = MkSwizzle (forall a. Ord a => [a] -> [a])

