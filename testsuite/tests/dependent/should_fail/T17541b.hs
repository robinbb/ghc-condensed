{-# LANGUAGE GADTs #-}

module T17541b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data T k :: k -> Type where
    MkT1 :: T Type Int
    MkT2 :: T (Type -> Type) Maybe
