module T21447 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)
import GHC.Exts  (TYPE)

type H :: TYPE r -> Type
newtype H a where
  H :: a -> H a
