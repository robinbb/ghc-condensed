{-# LANGUAGE ExistentialQuantification, MagicHash,
             TypeApplications #-}

module HasFieldFail02 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(True))
import Data.Function (id)

import GHC.Records (HasField(..))

data T = MkT { foo :: forall a . a -> a }

-- This should fail because foo is higher-rank.
x = getField @"foo" (MkT id)

data U = forall b . MkU { bar :: b }

-- This should fail because bar is a naughty record selector (it
-- involves an existential).
y = getField @"bar" (MkU True)
