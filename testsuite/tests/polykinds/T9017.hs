
module T9017 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Control.Monad (Monad(return))

import Control.Arrow

foo :: a b (m b)
foo = arr return
