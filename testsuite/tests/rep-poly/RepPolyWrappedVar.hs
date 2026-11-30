{-# LANGUAGE UnboxedTuples #-}
{-# LANGUAGE MagicHash #-}

module RepPolyWrappedVar where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import GHC.Exts

primop :: forall (l :: Levity) (a :: TYPE ('BoxedRep l)).
          a -> Int -> (State# RealWorld -> (# State# RealWorld, Bool #))
       -> State# RealWorld -> (# State# RealWorld, Weak# Int #)
primop = mkWeak# @a @Int @Bool
