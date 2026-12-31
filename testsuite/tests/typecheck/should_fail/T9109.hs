
module T9109 where

import Prelude

data G a where
  GBool :: G Bool

foo GBool = True
