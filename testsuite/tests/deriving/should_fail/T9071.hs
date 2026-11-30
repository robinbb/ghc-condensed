{-# LANGUAGE DeriveFunctor #-}
module T9071 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Functor (Functor)

import T9071a

newtype K a b = K a
newtype F a = F (Mu (K a)) deriving Functor

