
{-# LANGUAGE PatternGuards #-}

module M where

import Data.Maybe (Maybe(Just))
import Prelude (undefined)
import Data.Bool (otherwise)

f | Just x <- undefined,
    let y = x,
    undefined x y
  = ()
  | otherwise = undefined

