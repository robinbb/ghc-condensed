{-# LANGUAGE PartialTypeSignatures #-}

module T14449 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: a -> b -> _
f x y = [x, y]
