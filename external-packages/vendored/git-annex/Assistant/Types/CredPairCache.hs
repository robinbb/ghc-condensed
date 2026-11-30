{- git-annex assistant CredPair cache.
 -
 - Copyright 2014 Joey Hess <id@joeyh.name>
 -
 - Licensed under the GNU AGPL version 3 or higher.
 -}

module Assistant.Types.CredPairCache where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.IO (IO)

import Types.Creds

import Control.Concurrent
import qualified Data.Map as M

type CredPairCache = MVar (M.Map Login Password)

newCredPairCache :: IO CredPairCache
newCredPairCache = newMVar M.empty
