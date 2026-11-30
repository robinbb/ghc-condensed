{-# LANGUAGE LinearTypes #-}
module LinearVar where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined)

import GHC.Types (Multiplicity)

f :: a %(m :: Multiplicity) -> b
f = undefined :: a -> b
