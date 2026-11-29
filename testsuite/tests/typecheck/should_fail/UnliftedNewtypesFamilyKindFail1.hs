{-# LANGUAGE MagicHash #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE UnliftedNewtypes #-}

module UnliftedNewtypesFamilyKindFail1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data family DF (a :: Type) :: 5
