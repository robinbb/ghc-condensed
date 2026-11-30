{-# LANGUAGE TypeApplications #-}
module T13902 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

f :: a -> a
f x = x

g :: Int
g = f @Int 42 5
