{-# LANGUAGE MagicHash, UnboxedTuples #-}

module RepPolyTuple4 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import GHC.Exts ( TYPE )

bar :: forall r (a :: TYPE r). a -> a -> (# a, a #)
bar = (# , #) @_ @_
