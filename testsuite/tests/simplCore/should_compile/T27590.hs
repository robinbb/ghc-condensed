{-# LANGUAGE RequiredTypeArguments #-}

module Foo where

import Prelude

wombat :: forall a -> a -> Maybe a
{-# INLINE wombat #-}
wombat _ x = Just x

g y = wombat Int (y+y)
      -- wombat /should/ inline here
