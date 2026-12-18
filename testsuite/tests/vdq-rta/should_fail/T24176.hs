{-# LANGUAGE QuantifiedConstraints, RequiredTypeArguments #-}
module T24176 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: (forall b -> Eq b) => a
f = f
