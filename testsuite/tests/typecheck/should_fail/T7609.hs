{-# LANGUAGE TypeOperators #-}

module T7609 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data X a b

f :: (a `X` a, Maybe)
f = undefined

g :: (a `X` a) => Maybe
g = undefined