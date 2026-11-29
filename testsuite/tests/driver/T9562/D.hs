{-# LANGUAGE TypeFamilies #-}

module D where

import Prelude  -- prelude-imports: no dump; list the names by hand

import A
import C

type instance F a b = a

unsafeCoerce :: a -> b
unsafeCoerce x = oops x x
