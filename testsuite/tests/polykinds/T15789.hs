{-# Language LiberalTypeSynonyms #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind

type Cat ob = ob -> ob -> Type

data Zero :: forall (cat :: forall xx. xx -> Type) a. forall b. Cat (forall b. cat b u)
