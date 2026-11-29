{-# LANGUAGE TypeFamilies #-}
module M2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data family TD a

data instance TD () = TDI
  deriving Show
