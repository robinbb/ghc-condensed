{-# LANGUAGE RequiredTypeArguments #-}

module T23740a where

import Prelude  -- prelude-imports: no dump; list the names by hand

a = 10

f :: a -> a
f = id