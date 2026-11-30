module C where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import qualified B1
import qualified B2

x = [B1.f,B2.f]
