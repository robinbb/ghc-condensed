{-# LANGUAGE RequiredTypeArguments #-}
{-# LANGUAGE NamedWildCards #-}

module T23738_wild where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))

idv :: forall a -> a -> a
idv (type t) (x :: t) = x

rBool = idv _ True
rChar = idv _ 'x'

rMaybeBool = idv (Maybe _) (Just True)
rMaybeChar = idv (Maybe _) (Just 'x')