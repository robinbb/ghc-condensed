module T18455 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a

instance C (Either a b) where
  {-# SPECIALISE instance forall a. forall b. C (Either a b) #-}
