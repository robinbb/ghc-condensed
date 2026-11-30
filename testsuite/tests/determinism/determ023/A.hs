{-# LANGUAGE CPP #-}
module A where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

{-# DEPRECATED foo "abc" #-}

foo = ()
