{-# language ConstraintKinds #-}
{-# language FunctionalDependencies #-}
{-# language UndecidableInstances #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind (Type)
import GHC.Exts (Constraint)

class Ríki (p :: i -> i -> Type)
class (Ríki p) => Varpi p q f | f -> p q
instance Varpi () () f => Varpi (->) (->) (Either f) where
