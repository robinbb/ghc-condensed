-- #2055

module Foo where

import Data.Bool (Bool(True))

import qualified Data.List

foo genericReplicate = genericReplicate True

