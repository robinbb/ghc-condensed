module IfThenElseIx where

import Data.Ix (Ix, )
import Prelude hiding (ifThenElse)  -- the module defines its own
ifThenElse :: Bool -> a -> a -> a
ifThenElse True x _ = x
ifThenElse False _ x = x

data T = A | B deriving (Eq, Ord, Ix)
