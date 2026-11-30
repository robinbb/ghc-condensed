module Ctx where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))

f :: (Monad m, Eq a) => a -> m a -> Bool
f x y = (return x == y)

