-- !!! Checking that lazy name clashing works
module ShouldCompile where

import Prelude (fromInteger)

import Data.Ord (Ord)
import Data.Int (Int)

import Data.List ( sort )

sort :: Int
sort = 3

foo :: Int
foo = ShouldCompile.sort

baz :: (Ord a) => [a] -> [a]
baz = Data.List.sort

