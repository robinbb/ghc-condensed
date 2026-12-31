module T14487 where

import Prelude

import T14487A hiding (duplicateName)

test = X duplicateName

duplicateName = 5
