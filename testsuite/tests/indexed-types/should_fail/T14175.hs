{-# LANGUAGE TypeFamilies #-}

module T14175 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type family PComp (k :: j -> Type) (x :: k) :: ()
