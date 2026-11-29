{-# LANGUAGE PartialTypeSignatures #-}
module Foo where

import Data.Bool (Bool)
import Data.Ord (Ord((>)))
import Text.Show (Show)

f :: (Show a) => a -> _ -> Bool
f x y = x>x
