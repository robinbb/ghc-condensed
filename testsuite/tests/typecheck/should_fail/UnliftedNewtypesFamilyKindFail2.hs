{-# LANGUAGE UnliftedNewtypes #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE MagicHash #-}

module UnliftedNewtypesFamilyKindFail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data family F k :: k
newtype instance F 5 = MkF (F 5)
