{-# LANGUAGE FunctionalDependencies #-}

module FunDepOrigin1b where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe(Nothing))
import Data.Bool (Bool(False, True))

class C a b | a -> b where
  op :: a -> b -> b

-- foo :: (C Bool (Maybe a), C Bool [b]) => x -> (Maybe a, [b])
foo _ = (op True Nothing, op False [])

-- See Note [ei_suppress: suppressing confusing errors] in GHC.Tc.Errors
