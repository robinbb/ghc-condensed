module T15723B where

import Data.Function (($))
import Data.Int (Int)

import T15723A

test :: Int -> Int
test x = {-# SCC test1 #-} foo $ foo x
