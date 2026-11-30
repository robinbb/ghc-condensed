{- git-annex command
 -
 - Copyright 2015 Joey Hess <id@joeyh.name>
 -
 - Licensed under the GNU AGPL version 3 or higher.
 -}

module Command.Required where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Command
import Logs.PreferredContent
import qualified Command.Wanted

cmd :: Command
cmd = Command.Wanted.cmd' "required" "get or set required content expression"
	requiredContentMapRaw
	requiredContentSet
