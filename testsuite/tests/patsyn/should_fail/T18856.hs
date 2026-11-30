{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module T18856 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(False, True))
import Data.Int (Int)

pattern P ::  Int -> Bool -> (Int, Bool, [(Bool,Bool)])
pattern P p q <- (q, p, [(True,False)])

