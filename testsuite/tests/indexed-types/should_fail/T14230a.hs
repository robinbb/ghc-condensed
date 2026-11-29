{-# LANGUAGE GADTs #-}
{-# LANGUAGE TypeFamilies #-}
module T14230a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class C a where
  data CD k (a :: k) :: k -> Type

instance C (Maybe a) where
  data CD k (a :: k -> Type) :: (k -> Type) -> Type
