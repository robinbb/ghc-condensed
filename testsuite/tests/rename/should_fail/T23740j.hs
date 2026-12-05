{-# LANGUAGE RequiredTypeArguments #-}

module T23740j where

import Prelude  -- prelude-imports: no dump; list the names by hand

x :: ()
x = a
  where
    a = ()
    _f :: a -> a
    _f = _f
