
{-# LANGUAGE PatternGuards #-}

module M where

import Data.Maybe (Maybe(Just))
import Prelude (undefined)

f | Just x <- undefined,
    let y = x,
    undefined x y
  = ()

