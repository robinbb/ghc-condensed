{-# LANGUAGE TypeApplications #-}
module T13680 where

import Data.Int (Int)

foo :: [Int]
foo = [] @Int
