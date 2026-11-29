module A where

import Data.Maybe (Maybe(Just))
import Data.Int (Int)

{-# NOINLINE val #-}
val :: Maybe Int
val = Just 42
