module System.LookupEnv (lookupEnv) where

import Data.List (lookup)
import Data.Maybe (Maybe)
import Data.Function (($))
import Data.Functor (Functor(fmap))
import Data.String (String)
import System.IO (IO)

import System.Environment (getEnvironment)

lookupEnv :: String -> IO (Maybe String)
lookupEnv envVar = fmap (lookup envVar) $ getEnvironment
