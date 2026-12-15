{-# LANGUAGE GADTs        #-}
{-# LANGUAGE TypeFamilies #-}

module T6129 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data family D a
data instance D _ = DInt

data X a where
  X1 :: X DInt
