{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where

import Prelude (fromInteger)

import Data.Int (Int)
import Data.String (String)

pattern Single{x} = [x]

-- Selector
selector :: Int
selector = x [5]

update :: [String]
update = ["String"] { x = "updated" }
