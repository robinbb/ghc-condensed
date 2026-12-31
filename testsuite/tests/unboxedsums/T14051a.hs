{-# LANGUAGE UnboxedSums #-}

module T14051a where

import Prelude

func :: s -> (# Bool | Bool #)
func _ = (# True | #)
