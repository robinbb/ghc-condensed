{-# LANGUAGE UndecidableInstances #-}
module Callee where

import Prelude (fromInteger)

import Data.Int (Int)

import Ty
import Mid ()

instance CB a => CB (T a) where
  opB _ = 2

instance CB Int where
  opB _ = 8
