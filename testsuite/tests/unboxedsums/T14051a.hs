{-# LANGUAGE UnboxedSums #-}

module T14051a where

import Data.Bool (Bool(True))

func :: s -> (# Bool | Bool #)
func _ = (# True | #)
