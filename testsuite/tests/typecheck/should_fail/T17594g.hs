{-# LANGUAGE TypeAbstractions #-}

module T17594g where

import Prelude  -- prelude-imports: no dump; list the names by hand

id' :: forall {a}. a -> a
id' @_a x = x
