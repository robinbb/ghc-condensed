{-# LANGUAGE LinearTypes #-}
module LinearLet2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: a -> (a, a)
f x = let %1 y = x in (y, y)
