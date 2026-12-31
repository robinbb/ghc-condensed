{-# LANGUAGE MonadComprehensions #-}
-- Test for parallel list comp should work for monad comp as well:
--
-- GHC 6.4 erroneously reported that the 
-- bindings for q and z were unused
--
-- Note the parallel list comprehension,
-- which was the cause of the trouble

module ShouldCompile where

import Prelude
import Control.Monad.Zip (mzip)

t :: [Int]
t = [ q | _y <- [1..10] 
        | z <- [30..40], let q = z*z]
