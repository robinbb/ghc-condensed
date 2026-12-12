{-# LANGUAGE RequiredTypeArguments, GADTs #-}

module T25127_fail_arity where

import Prelude  -- prelude-imports: no dump; list the names by hand

data KindVal a where
  K :: forall k.
       forall (a::k) ->
       k ->
       KindVal a

data ProxyVis a where
  V :: forall k.
       forall (a::k) ->
       ProxyVis a

f0 K         = ()   -- too few
f1 (K _a)     = ()   -- too few
f2 (K _a _b)   = ()   -- just right
f3 (K _a _b _c) = ()   -- too many

g0 V       = ()  -- too few
g1 (V _a)   = ()  -- just right
g2 (V _a _b) = ()  -- too many
