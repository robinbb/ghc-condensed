{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_n_args where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined)

f :: a -> forall b -> b
f x (type y) z = undefined