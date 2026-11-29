{-# LANGUAGE TypeFamilies #-}

module F where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type family F a :: Type
