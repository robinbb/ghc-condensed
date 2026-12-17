module A where

import Prelude (Int, fromInteger)
import Data.Bits (bitSize)

import O ()

x = bitSize (0 :: Int) -- Generate a silly warning, so we know A was really
                       -- compiled (and thus the reason B fails is that the
                       -- bug is fixed)
