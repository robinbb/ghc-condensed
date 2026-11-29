module Types
  ( SOHandles(..)
  , SOHandleExport
  ) where

import Data.String (String)
import System.IO (IO)

import Foreign

data SOHandles = SOHandles
  { someData :: String
  , someFn :: Int -> IO ()
  }

type SOHandleExport = IO (StablePtr SOHandles)
