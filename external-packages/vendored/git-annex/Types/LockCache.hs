{- git-annex lock cache data types
 - 
 - Copyright 2014 Joey Hess <id@joeyh.name>
 -
 - Licensed under the GNU AGPL version 3 or higher.
 -}

module Types.LockCache (
	LockCache,
	LockHandle
) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Utility.LockPool (LockHandle)

import qualified Data.Map as M
import Utility.OsPath

type LockCache = M.Map OsPath LockHandle
