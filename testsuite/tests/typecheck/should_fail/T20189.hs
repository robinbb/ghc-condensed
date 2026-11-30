{-# LANGUAGE ImpredicativeTypes #-}
{-# LANGUAGE TypeFamilies #-}
module T20189 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Text.Show (Show)
import System.IO (IO)
import Prelude (type (~))

y :: (t ~ (forall x . Show x => x -> IO ())) => t
y = _

