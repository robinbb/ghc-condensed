module T16609 where

import Data.Maybe (Maybe)

data T1 a = MkT1 T2
data T2 = MkT2 (T1 Maybe)
