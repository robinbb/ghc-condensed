{-# LANGUAGE ImplicitParams #-}

-- Produced a duplicated error message in 7.0

module T5246 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)
import Prelude (undefined)

foo :: (?x :: Int) => a
foo = undefined

bar = let ?x = "hello"
      in foo
