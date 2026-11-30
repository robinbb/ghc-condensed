{- git-annex command
 -
 - Copyright 2023 Joey Hess <id@joeyh.name>
 -
 - Licensed under the GNU AGPL version 3 or higher.
 -}

module Command.Pull (cmd) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (($))

import Command
import Command.Sync hiding (cmd)

cmd :: Command
cmd = withAnnexOptions [jobsOption, backendOption] $
	command "pull" SectionCommon 
		"pull content from remotes"
		(paramRepeating paramRemote) (seek <--< optParser PullMode)
