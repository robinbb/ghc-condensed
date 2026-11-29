{-# LANGUAGE RequiredTypeArguments #-}

module Foo where

import Data.Maybe (Maybe(Just))
import Data.Int (Int)
import Prelude (Num((+)))

wombat :: forall a -> a -> Maybe a
{-# INLINE wombat #-}
wombat t x = Just x

g y = wombat Int (y+y)
      -- wombat /should/ inline here
