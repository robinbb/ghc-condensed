module T11458 where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(True))

optIntArg f = (f Nothing, f (Just True))

optIntArg2 f = (f (Just True), f Nothing)
