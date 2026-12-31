-- This unit depends on the home unit of B alone, which does not see base.
module C where

import B

newtype U = U T deriving stock Show
