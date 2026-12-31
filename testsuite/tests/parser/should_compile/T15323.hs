module T15323 where

import Prelude

data MaybeDefault v where
    TestParens  :: forall v . (Eq v) => MaybeDefault v
