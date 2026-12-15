-- an options pragma that needs more than 1k of buffer to read
{-# OPTIONS_GHC
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                -w #-}

module Pragma002 (f) where

-- This will make a warning (a rule that may never fire, since f might
-- inline first) if the pragma isn't picked up

import Prelude (Int)

f :: Int -> Int
f x = x
{-# INLINE f #-}
{-# RULES "f/id" forall x. f x = x #-}
