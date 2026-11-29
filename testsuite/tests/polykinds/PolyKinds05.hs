
module PolyKinds05 where

import Data.Maybe (Maybe)

data A f
data B = B1 (A Maybe)

-- Should work. `A` gets the polymorphic kind
--   forall k. k -> *
