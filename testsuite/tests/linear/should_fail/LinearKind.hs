{-# LANGUAGE LinearTypes #-}
module LinearKind where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data A :: Type %1 -> Type
