{-# LANGUAGE LinearTypes #-}
module LinearLet5 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: a -> (a, a)
f x = let %1 y = x ; %1 z = y in (z, y)
