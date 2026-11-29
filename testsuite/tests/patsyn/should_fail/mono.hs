{-# LANGUAGE PatternSynonyms #-}
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern Single x = [(x :: Int)]

f :: [Bool] -> Bool
f (Single x) = x
