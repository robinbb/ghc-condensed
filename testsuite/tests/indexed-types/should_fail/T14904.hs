{-# LANGUAGE TypeFamilies #-}

module T14904 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type family F f :: Type where
   F ((f :: forall a. g a) :: forall a. g a) = Int
