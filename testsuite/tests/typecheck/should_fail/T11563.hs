{-# LANGUAGE Haskell2010 #-}
module T11563 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a = MkT
class C t
instance C s => C T
