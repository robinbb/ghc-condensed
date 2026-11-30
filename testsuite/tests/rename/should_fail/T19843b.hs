{-# LANGUAGE ViewPatterns #-}

module T19843b where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (map, even, undefined, Bool)

foo (Map even -> xs) = undefined
