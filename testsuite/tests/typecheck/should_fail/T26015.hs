{-# LANGUAGE MonoLocalBinds, GADTs, TypeFamilies #-}

module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a
type instance F Int = Bool

data T where
  T1 :: a -> T
  T2 :: Int -> T

woo :: (a ~ Int) => Int -> F a
woo = error "urk"

f x = case x of
         T1 _y -> not (woo 3)
         T2 -> True
