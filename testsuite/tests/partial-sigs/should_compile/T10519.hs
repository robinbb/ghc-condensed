{-# LANGUAGE PartialTypeSignatures #-}
module T10519 where

import Data.Bool (Bool)
import Data.Eq (Eq((==)))

foo :: forall a. _ => a -> a -> Bool
foo x y = x == y
