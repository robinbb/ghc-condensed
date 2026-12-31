
{-# LANGUAGE PatternGuards #-}

module M where

import Prelude

f | Just x <- undefined,
    let y = x,
    undefined x y
  = ()
  | otherwise = undefined

