{-# LANGUAGE PartialTypeSignatures #-}
module T10519 where

import Prelude

foo :: forall a. _ => a -> a -> Bool
foo x y = x == y
