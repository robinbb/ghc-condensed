{-# LANGUAGE TypeFamilies #-}

module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import A
import C

type instance F a b = b

oops :: F a b -> a -> b
oops = const
