{-# LANGUAGE TypeOperators #-}
module T13947 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: () -> Int :~: Int
f = undefined
