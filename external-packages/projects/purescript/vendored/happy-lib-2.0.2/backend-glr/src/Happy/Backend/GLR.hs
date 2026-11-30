module Happy.Backend.GLR where

import Data.String (String)
import System.IO (IO)

import Paths_happy_lib

glrBackendDataDir :: IO String
glrBackendDataDir = getDataDir
