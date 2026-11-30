module T3823A where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)

import T3823B

data A = X { x :: Bool } | Y

y :: A -> A
y = \_ -> Y
