{-# LANGUAGE TypeFamilies         #-}

module T7019a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

class Context c where
  func1 :: c -> String

-- Illegal forall in context
class (forall b. Context (Associated a b)) => Class a where
  data Associated a :: Type -> Type


