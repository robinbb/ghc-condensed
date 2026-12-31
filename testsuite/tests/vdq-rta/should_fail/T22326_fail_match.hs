{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_match where

import Prelude

f :: forall t -> t -> ()
f (type (Maybe _a)) _x = ()