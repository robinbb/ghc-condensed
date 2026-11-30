module D where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import A
import C

typeRepX :: Fingerprint
typeRepX = mkTyConApp Fingerprint

