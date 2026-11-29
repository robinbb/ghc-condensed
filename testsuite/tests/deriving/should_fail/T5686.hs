{-# LANGUAGE TypeFamilies, DeriveFunctor #-}
module T5686 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data U a = U (G a) deriving Functor

class A a where
   type G a
