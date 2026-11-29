{-# LANGUAGE TypeFamilies #-}
module AssocTyDef05 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Cls a where
    type Typ a
    type Typ = Maybe
      -- Too few params for default