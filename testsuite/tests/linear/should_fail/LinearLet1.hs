{-# LANGUAGE LinearTypes #-}
module LinearLet where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: a %1 -> (a,a)
f x = let y = x in (y,y)
