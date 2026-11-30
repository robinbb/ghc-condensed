{- git-annex repository versioning
 -
 - Copyright 2010-2018 Joey Hess <id@joeyh.name>
 -
 - Licensed under the GNU AGPL version 3 or higher.
 -}

module Types.RepoVersion where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Int (Int)
import Text.Read (Read)
import Text.Show (Show)

newtype RepoVersion = RepoVersion { fromRepoVersion :: Int }
	deriving (Eq, Ord, Read, Show)
