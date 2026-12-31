{-# LANGUAGE TypeApplications #-}
module T13680 where

import Prelude

foo :: [Int]
foo = [] @Int
