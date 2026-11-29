module Ctx where

import Data.Bool (Bool)
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))

f :: (Monad m, Eq a) => a -> m a -> Bool
f x y = (return x == y)

