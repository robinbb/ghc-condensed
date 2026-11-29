{-# LANGUAGE LinearTypes #-}
module LinearLet8 where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Unbound multiplicity annotation
f :: a %1 -> a
f x = let %p y = x in y
