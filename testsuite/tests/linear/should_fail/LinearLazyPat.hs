{-# LANGUAGE LinearTypes #-}
module LinearLazyPat where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: (a,b) %1 -> (b,a)
f ~(x,y) = (y,x)
