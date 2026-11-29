{-# LANGUAGE DefaultSignatures #-}
{-# LANGUAGE ImpredicativeTypes #-}
module T16326_Fail11 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  m :: b -> a
  default m :: (forall x -> x) ~ b => b -> a
  m = undefined
