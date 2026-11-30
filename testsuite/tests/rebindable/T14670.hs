
module Lib where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (IO)

pure = undefined

foo :: IO ()
foo = do
  pure ()
