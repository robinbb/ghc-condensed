
module T9085 where

import Prelude

type family F a where
  F _ = Int
  F Bool = Bool
