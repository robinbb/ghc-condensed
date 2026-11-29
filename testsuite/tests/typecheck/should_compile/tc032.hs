module ShouldSucceed where

import Data.Char (Char)

data AList b = Node b [b] | Other (b,Char)
