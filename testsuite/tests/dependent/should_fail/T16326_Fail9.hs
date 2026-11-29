{-# LANGUAGE ImpredicativeTypes #-}
{-# LANGUAGE TypeApplications #-}
module T16326_Fail9 where

import Prelude  -- prelude-imports: no dump; list the names by hand

lol :: forall a. a
lol = undefined

t :: Bool
t = lol @(forall a -> a -> a) undefined True
