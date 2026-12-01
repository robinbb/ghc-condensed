{-# LANGUAGE TypeFamilies #-}
module M2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type AT a

instance C () where
  type AT () = Bool
