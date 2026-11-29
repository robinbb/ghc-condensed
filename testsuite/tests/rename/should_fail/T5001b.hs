{-# LANGUAGE DefaultSignatures #-}
module T5001b where

import Prelude  -- prelude-imports: no dump; list the names by hand

class GEnum a where
     genum :: [a]
     default genum :: [a]
     genum = undefined

instance GEnum Int where
     {-# INLINE genum #-}
