module T13585b where

import Data.Maybe (Maybe(Nothing))
import Data.Foldable (Foldable(foldMap))

import T13585a
import Data.Monoid

extractZonedTime :: Maybe ()
extractZonedTime = ala First foldMap [Nothing]
