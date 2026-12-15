-- an options pragma that needs more than 1k of buffer to read
{-# OPTIONS_GHC
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                -w #-}

module Pragma002 (f) where

-- This will make a warning (a use of a deprecated function) if the pragma
-- isn't picked up

import Data.Bits (bitSize)
import Prelude (Int)

f :: Int -> Int
f = bitSize
