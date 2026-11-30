module T22662 where

import Prelude (fromInteger)

import Control.Monad (Monad(return), sequence_)

import Data.Set

foo x = sequence_ [ f y | y <- x ]
  where f _ = return (fromList [0])
