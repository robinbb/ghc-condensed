{-# LANGUAGE GADTs #-}
{-# LANGUAGE TypeFamilies #-}
module T13780b where

import Data.Bool (Bool(False, True))
import Prelude (type (~))

data family Sing (a :: k)

data instance Sing (z :: Bool) =
    z ~ False => SFalse
  | z ~ True  => STrue
