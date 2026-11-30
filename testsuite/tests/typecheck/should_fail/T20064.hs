{-# LANGUAGE FunctionalDependencies #-}

module T20064 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

data AB a b = AB

class C a b | a -> b where
  meth :: AB a b -> b

ab :: AB Int b
ab = AB

--foo :: C Int b => b
foo = meth ab
