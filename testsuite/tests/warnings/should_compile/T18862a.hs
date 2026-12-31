{-# LANGUAGE NoTypeOperators #-}

module T18862a where

import Prelude

f :: (a ~ b) => a -> b
f = id
