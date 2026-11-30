{-# LANGUAGE TypeApplications, TypeFamilies #-}

module RepPolyArgument where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined)

import GHC.Exts

type R :: forall k. k
data family R

foo = undefined (undefined @(R @RuntimeRep))
