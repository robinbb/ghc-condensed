{-# LANGUAGE ImplicitParams, MagicHash #-}
module T24298 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(True))

f = let ?foo = 4# in True
