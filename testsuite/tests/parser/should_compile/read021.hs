-- !!! Empty export list

module ShouldCompile() where

import Prelude

instance Show (a->b) where
  show _ = "<<function>>"
