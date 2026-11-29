{-# LANGUAGE UnboxedTuples #-}

module T9404 where

import Prelude (seq)

foo _ = case seq () (# #) of (# #) -> ()
foo2 _ = case () `seq` (# #) of (# #) -> ()
