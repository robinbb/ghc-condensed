
module Distribution.Simple.BuildWay where

import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Enum (Enum)
import Data.String (String)
import Text.Read (Read)
import Text.Show (Show)

data BuildWay = StaticWay | DynWay | ProfWay | ProfDynWay
  deriving (Eq, Ord, Show, Read, Enum)

-- | Returns the object/interface extension prefix for the given build way (e.g. "dyn_" for 'DynWay')
buildWayPrefix :: BuildWay -> String
buildWayPrefix = \case
  StaticWay -> ""
  ProfWay -> "p_"
  DynWay -> "dyn_"
  ProfDynWay -> "p_dyn_"
