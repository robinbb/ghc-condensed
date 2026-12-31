module Bug where

import Prelude

type family F a

g :: forall a. a
g = f
  where
    f :: (F b ~ a) => a
    f = undefined
