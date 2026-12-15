{-# LANGUAGE TypeFamilies #-}
module AssocTyDef03 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Cls a where
    data Typ a
    type Typ _ = Int
      -- Default for data family :-(