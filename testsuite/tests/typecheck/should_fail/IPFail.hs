{-# LANGUAGE ImplicitParams #-}

module IPFail where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Data.Int (Int)

f0 :: (?x :: Int) => () -> Bool
f0 () = let ?x = 5 in ?x
