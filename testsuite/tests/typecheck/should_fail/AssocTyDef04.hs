{-# LANGUAGE TypeFamilies #-}
module AssocTyDef04 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Cls a where
    type Typ a
    type Typ a = Maybe
      -- Wrong kind for default