module T19347b where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude  -- prelude-imports: no dump; list the names by hand

(%%) :: [a] -> [a] -> [a]
(%%) = (++)
{-# ANN (T19347b.%%) "This is an annotation" #-}
