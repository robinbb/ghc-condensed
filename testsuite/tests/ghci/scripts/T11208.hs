module T11208 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import qualified Prelude as P

f n = n P.+ 1

g h (P.Just x) = P.Just (h x)
g _ P.Nothing  = P.Nothing
