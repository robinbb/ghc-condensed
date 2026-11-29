{-# LANGUAGE LinearTypes #-}
module LinearLet4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Types

f :: a -> (a, a)
f x = let %1 y = x ; %'Many z = y in (z, z)
