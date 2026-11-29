module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

f :: forall a (p :: Maybe a -> Type) (m :: Maybe a). p m
f = go
  where
    go :: forall a' (m' :: Maybe a'). p m'
    go = undefined
