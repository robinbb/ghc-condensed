{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_n_args where

import Prelude

f :: a -> forall b -> b
f _ (type _) _ = undefined