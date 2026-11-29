{-# LANGUAGE MagicHash #-}
module M where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

i :: forall k (f :: k -> RuntimeRep) (g :: k) (a :: TYPE (f g)). a -> a
i = i

x = i 0#
