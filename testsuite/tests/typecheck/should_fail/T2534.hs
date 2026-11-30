module T2534 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (foldr)
import Control.Monad (Monad((>>=)))

foo = foldr (>>=) [] []
