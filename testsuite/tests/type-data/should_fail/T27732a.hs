{-# LANGUAGE TypeData, LazyFieldAnnotations #-}
module T27732a where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data T a = Cons ~a
