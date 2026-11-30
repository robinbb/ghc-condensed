module Happy.Backend.GLR where

import Data.String (String)
import System.IO (IO)

import Happy.Paths

glrBackendDataDir :: IO String
glrBackendDataDir = getDataDir
