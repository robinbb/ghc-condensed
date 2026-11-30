module Main (main) where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)

import System.IO (IO)

import qualified ChangeState
import qualified ChangeVersion
import qualified CheckpointCutsEvent
import qualified Exceptions
import qualified RemoveEvent
import qualified SlowCheckpoint

main :: IO ()
main = do
  ChangeState.test
  ChangeVersion.test
  CheckpointCutsEvent.main
  Exceptions.test
  RemoveEvent.test
  SlowCheckpoint.main
