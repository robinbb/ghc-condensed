{-# LANGUAGE DefaultSignatures #-}

module ExplicitSpecificity6 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where

instance forall {a} {b}. C (Either a b) where
  {-# SPECIALISE instance forall {a}. C (Either a Int) #-}


