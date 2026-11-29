{-# Language    TypeFamilies        #-}
{-# Language    TypeApplications    #-}
{-# Language    TypeOperators       #-}
{-# Language    GADTs               #-}

module T15797 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind

class Ríki (obj :: Type) where
  type Obj :: obj -> Constraint
  type forall k . Obj = Bæ @k :: k -> Constraint

class    Bæ    (a :: k)
instance Bæ @k (a :: k)

data
  EQ :: forall ob. ob -> ob -> Type where
  EQ :: EQ a a

instance
  Ríki (EQ @ob)
