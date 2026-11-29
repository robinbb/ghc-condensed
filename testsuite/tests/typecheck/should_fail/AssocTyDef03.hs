{-# LANGUAGE TypeFamilies #-}
module AssocTyDef03 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Cls a where
    data Typ a
    type Typ a = Int
      -- Default for data family :-(