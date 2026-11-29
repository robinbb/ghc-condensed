{-# LANGUAGE NoTypeOperators #-}

module T18862a where

import Data.Function (id)
import Prelude (type (~))

f :: (a ~ b) => a -> b
f = id
