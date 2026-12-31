
module T12468 where

import Prelude

data T a where
    I :: T Int

f :: T a -> a
f I = _
