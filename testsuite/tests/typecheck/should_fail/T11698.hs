{-# LANGUAGE MonoLocalBinds #-}
module T11698 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(True))
import Data.Function (const)

f x = (k 'v', k True)
  where
    h = const True x
    k z = const h (k z) -- k type should not be generalized because h is closed.
