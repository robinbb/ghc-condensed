{-# OPTIONS_GHC -Wredundant-constraints #-}

module T14237 where

import Prelude

f :: (Integer ~ a) => a -> Integer
f = (+ 1)
