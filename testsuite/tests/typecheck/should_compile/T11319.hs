{-# LANGUAGE ImpredicativeTypes #-}

-- Sept 16: this compiles again now, because I've weakened
--          ImpredicativeTypes a lot

module T11319 where

import Data.Maybe (Maybe(Nothing))
import Control.Monad (Monad(return))

f :: Monad m => m (Maybe a)
f = return Nothing
