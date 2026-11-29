{-# LANGUAGE PatternSynonyms #-}
module Foo( R(P,x)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Q = Q Int

data R = R

pattern P{x} = Q x
