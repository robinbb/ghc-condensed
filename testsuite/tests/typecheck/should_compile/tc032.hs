module ShouldSucceed where

import Prelude

data AList b = Node b [b] | Other (b,Char)
