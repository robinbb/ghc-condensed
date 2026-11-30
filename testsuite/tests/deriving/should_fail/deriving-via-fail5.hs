{-# LANGUAGE DerivingVia #-}
{-# LANGUAGE StandaloneDeriving #-}
module DerivingViaFail5 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Text.Show (Show)

import Data.Functor.Identity

newtype Foo4 a = Foo4 a
deriving via (Identity b)
  instance Show (Foo4 a)
