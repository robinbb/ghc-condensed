{-# Language TypeFamilies     #-}
{-# Language TypeApplications #-}

module T15793 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind

type family
  F1 (a :: Type) :: Type where
  F1 a = Maybe a

f1 :: F1 a
f1 = Nothing

type family
  F2 :: forall (a :: Type). Maybe a where
  F2 @a = 'Nothing
