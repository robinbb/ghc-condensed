-- Compiled with package r alone visible: none of its dependencies is base, and
-- GHC does not take the hidden one.
module NoBase where

import R

y :: forall a. a -> a
y = r
