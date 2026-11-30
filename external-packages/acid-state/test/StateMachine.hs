module Main (main) where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)

import System.IO (IO)

import           Control.Monad (unless)
import           Data.Acid.KeyValueStateMachine
import           System.Exit (exitFailure)

main :: IO ()
main = do ok <- tests
          unless ok exitFailure
