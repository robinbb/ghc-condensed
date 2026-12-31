module Distribution.Solver.Types.Flag
    ( FlagType(..)
    ) where

import Prelude

data FlagType = Manual | Automatic
  deriving (Eq, Show)
