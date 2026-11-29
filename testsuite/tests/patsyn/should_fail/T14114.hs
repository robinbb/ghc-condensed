{-# LANGUAGE PatternSynonyms #-}
module T14114 where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern Foo1 a <- (a,a)
pattern Foo2 a  = (a,a)
pattern Foo3 a <- (a,a) where
  Foo3 a = (a,a)
