{-# LANGUAGE UndecidableInstances #-}

module Test where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (length)
import Data.Bool (Bool)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Text.Show (Show(show))

instance {-# OVERLAPPABLE #-} Show a => Eq a where
   x == y =  length (show x) == length (show y)

f :: Show a => a -> a -> Bool
f x y = x == y

p = f (3 :: Int) 4
