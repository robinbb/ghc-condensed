{-# OPTIONS_GHC -Wall #-}
-- On GHC 6.0 and earlier, this parallel list comprehension generated
-- an incorrect unused-binding warning.

module ShouldCompile where

import Prelude

t :: [(Char,Char)]
t = [ (a,b) | a <- "foo" | b <- "bar" ]
