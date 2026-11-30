{-# OPTIONS_GHC -Wall #-}
{-# LANGUAGE MonadComprehensions #-}
-- Test for parallel list comp, which should work for monad comp as well:
--
-- On GHC 6.0 and earlier, this parallel list comprehension generated
-- an incorrect unused-binding warning.

module ShouldCompile where

import Control.Monad (return, (>>=))
import Control.Monad.Zip (mzip)

import Data.Char (Char)

t :: [(Char,Char)]
t = [ (a,b) | a <- "foo" | b <- "bar" ]
