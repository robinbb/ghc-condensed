{-# LANGUAGE UndecidableInstances #-}
module Callee where

import Data.Int (Int)

import Ty

instance CB a => CB (T a)
instance CB Int
