{- credentials
 -
 - Copyright 2014 Joey Hess <id@joeyh.name>
 -
 - Licensed under the GNU AGPL version 3 or higher.
 -}

module Types.Creds where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.String (String)

type Creds = String -- can be any data that contains credentials

type CredPair = (Login, Password)
type Login = String
type Password = String
