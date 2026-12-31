{-# LANGUAGE UndecidableInstances #-}
module Callee where

import Prelude

import Ty

instance CB a => CB (T a)
instance CB Int
