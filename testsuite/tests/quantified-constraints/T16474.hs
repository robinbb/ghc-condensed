{-# LANGUAGE QuantifiedConstraints #-}
{-# LANGUAGE TypeFamilies #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Exts (Constraint)

class (forall a. A t a => A t [a]) => B t where
    type A t a :: Constraint

instance B t => B [t] where
    type A [t] a = A t a
