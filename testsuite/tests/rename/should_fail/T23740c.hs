{-# LANGUAGE RequiredTypeArguments #-}

module T23740c where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Int -> Int
f a = g a
  where
    g :: a -> a
    g = id