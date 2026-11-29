{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_match where

import Data.Maybe (Maybe)

f :: forall t -> t -> ()
f (type (Maybe a)) x = ()