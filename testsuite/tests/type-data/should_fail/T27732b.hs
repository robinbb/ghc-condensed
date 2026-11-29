{-# LANGUAGE TypeData, LazyFieldAnnotations #-}
module T27732b where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data T a where
     Cons :: ~a -> T a
