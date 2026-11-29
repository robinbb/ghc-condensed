{-# LANGUAGE TypeData #-}
module TDRecursive where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data T f = K (f (K Int))
