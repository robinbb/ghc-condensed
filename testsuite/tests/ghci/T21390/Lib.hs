{-# OPTIONS_GHC -O0 -fobject-code #-}

module Lib (Ty(..)) where

import Data.Maybe (Maybe)
import Data.Int (Int)

-- We need to ensure that this *isn't* unpacked.
data Ty = Ty {-# NOUNPACK #-} !(Maybe Int)

