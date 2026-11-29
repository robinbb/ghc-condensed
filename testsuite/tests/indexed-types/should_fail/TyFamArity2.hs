{-# LANGUAGE TypeFamilies #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind (Type)

type family T a :: Type -> Type
type instance T Int Float = Char   -- must fail: extra arguments
