{-# LANGUAGE TypeFamilies #-}
module AssocTyDef06 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Cls a where
    type Typ a
    type Typ a b = Int
      -- Too many params for default
