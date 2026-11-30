module T3823B where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(True))

import {-# SOURCE #-} T3823A

data B = A A

a = x (X True)
b = y a
