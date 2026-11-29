{-# LANGUAGE RequiredTypeArguments #-}

module T23740j where

import Prelude  -- prelude-imports: no dump; list the names by hand

x :: ()
x = ()
  where
    a = a
    f :: a -> a
    f = f
