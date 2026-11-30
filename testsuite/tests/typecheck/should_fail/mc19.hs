-- Checks that the correct type is used checking the using clause of the transform

{-# LANGUAGE MonadComprehensions, TransformListComp #-}

module ShouldFail where

import Control.Monad.Zip (mzip)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.List(inits)

z :: [Int]
z = [x | x <- [3, 2, 1], then inits]

