{-# LANGUAGE QuantifiedConstraints #-}
module T16326_Fail12 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class (forall a -> Show a) => C a
