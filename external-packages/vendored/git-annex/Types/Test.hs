{- git-annex test data types.
 -
 - Copyright 2011-2026 Joey Hess <id@joeyh.name>
 -
 - Licensed under the GNU AGPL version 3 or higher.
 -}

module Types.Test where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe)
import Data.Bool (Bool)
import System.IO (IO)

import Test.Tasty.Options

import Types.Concurrency
import Types.Command
import Git.Types

data TestOptions = TestOptions
	{ tastyOptionSet :: OptionSet
	, keepFailuresOption :: Bool
	, fakeSsh :: Bool
	, concurrentJobs :: Maybe Concurrency
	, testGitConfig :: [(ConfigKey, ConfigValue)]
	, testDebug :: Bool
	, tapOutput :: Bool
	, internalData :: CmdParams
	}

type TestRunner = TestOptions -> IO ()
