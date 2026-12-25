{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where

import Prelude (error, fromInteger)

import Data.Int (Int)
import Data.String (String)

pattern Single{x} = [x]

-- Selector
selector :: Int
selector = x [5]

-- The update after a match on the synonym: Single does not cover [], so
-- the update alone may fail, an error in this compiler
update :: [String] -> [String]
update ss = case ss of
  s@Single{} -> s { x = "updated" }
  _ -> error "update: not a Single"
