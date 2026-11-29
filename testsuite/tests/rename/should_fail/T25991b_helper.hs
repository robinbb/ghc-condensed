{-# LANGUAGE TypeFamilies #-}

module T25991b_helper (C(..)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a b where
  type a # b
  (#) :: a -> b -> ()
