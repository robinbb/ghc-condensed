{-# LANGUAGE UnboxedTuples #-}

module T9404 where

import Prelude

foo _ = case seq () (# #) of (# #) -> ()
foo2 _ = case () `seq` (# #) of (# #) -> ()
