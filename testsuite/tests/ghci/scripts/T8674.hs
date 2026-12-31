module T8557 where

import Prelude

data family Sing (a :: k)
data instance Sing (_ :: [_]) = SNil
data instance Sing Bool = SBool

