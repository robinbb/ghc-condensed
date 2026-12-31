
module T18470 () where

import Prelude

type family Closed x where
  Closed Int = Bool
