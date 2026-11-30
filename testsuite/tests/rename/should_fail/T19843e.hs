{-# LANGUAGE PatternSynonyms #-}

module T19843e where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined, map, Maybe(Just))

pattern Mup k = Just k

foo (Map k) = undefined
