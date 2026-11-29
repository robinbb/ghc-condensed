{-# LANGUAGE TypeFamilies #-}

module T13571a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type family G a = (r :: Type)
