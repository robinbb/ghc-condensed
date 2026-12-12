{-# LANGUAGE PartialTypeSignatures #-}
module Foo where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Data.Ord (Ord((>)))
import Text.Show (Show)

f :: (Show a) => a -> _ -> Bool
f x _y = x>x
