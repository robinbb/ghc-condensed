{-# LANGUAGE MagicHash #-}
{-# LANGUAGE UnboxedTuples #-}

module RepPolyTupleSection where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import GHC.Exts

foo :: forall (r :: RuntimeRep) (a :: TYPE r). a -> (# Int#, a #)
foo = (# 3#, #)
