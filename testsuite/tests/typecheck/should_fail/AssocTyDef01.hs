{-# LANGUAGE TypeFamilies #-}
module AssocTyDef01 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class OtherCls a where
    type OtherTyp a

class Cls a where
    type Typ a
    type OtherType a = Int
      -- Default for another class AT: want error
