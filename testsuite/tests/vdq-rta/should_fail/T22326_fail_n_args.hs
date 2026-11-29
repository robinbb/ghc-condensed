{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_n_args where

import Prelude (undefined)

f :: a -> forall b -> b
f x (type y) z = undefined