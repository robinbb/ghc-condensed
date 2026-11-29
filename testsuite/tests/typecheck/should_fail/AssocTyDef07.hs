{-# LANGUAGE TypeFamilies #-}
module AssocTyDef07 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Cls a where
    type Typ a = Int
     -- Default without family
