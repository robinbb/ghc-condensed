{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_match where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe)

f :: forall t -> t -> ()
f (type (Maybe _a)) _x = ()