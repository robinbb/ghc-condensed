{-# LANGUAGE TypeFamilies #-}
module AssocTyDef04 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Cls a where
    type Typ a
    type Typ _ = Maybe
      -- Wrong kind for default