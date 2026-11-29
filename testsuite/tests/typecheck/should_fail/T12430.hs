{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeFamilyDependencies #-}
module T12430 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type C a = Int
type family F x = y | y -> x where
  F x = C x
