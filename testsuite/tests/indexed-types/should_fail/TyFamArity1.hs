{-# LANGUAGE TypeFamilies #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind (Type)

type family T a b :: Type
type instance T Int = IO   -- must fail: too few args
