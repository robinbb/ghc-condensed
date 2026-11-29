{-# LANGUAGE Haskell2010 #-}
module FancyContextsWithoutExtension1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type Showish = Show

f :: (Showish a) => a -> a
f = undefined

