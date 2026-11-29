-- !!! Empty export list

module ShouldCompile() where

import Text.Show (Show(show))

instance Show (a->b) where
  show f = "<<function>>"
