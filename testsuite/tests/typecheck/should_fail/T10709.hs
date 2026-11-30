module T10709 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (($), (.))
import Prelude (undefined)

import GHC.IO
import Control.Monad

x1 = replicateM 2 . mask
x2 = (replicateM 2 . mask) undefined
x3 = (replicateM 2 . mask) $ undefined
