module T7857 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (($))
import Prelude (undefined)

import Text.Printf

f :: a -> b
f = undefined

g i = f $ printf "" i
