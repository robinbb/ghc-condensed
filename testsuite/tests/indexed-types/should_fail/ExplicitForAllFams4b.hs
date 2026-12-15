{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeFamilies #-}

module ExplicitForAllFams4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family J a
type instance forall _a _b. J [_a]    = Float
type instance forall b.   J _      = Maybe b

data family K a
data instance forall _a _b. K (_a, Bool) = K5 Float
data instance forall b.   K _         = K6 (Maybe b)

data family L a
newtype instance forall _a _b. L (_a, Bool) = L5 { unL5 :: Float   }
newtype instance forall b.   L _         = L6 { unL56:: Maybe b }

class C a where
  type CT a b
  data CD a b

instance C Int where
  type forall a _b. CT [a] (a,a)     = Float
  data forall a _b. CD [a] (a,a)     = CD5 Float

instance C Bool where
  type forall b.   CT _ _           = Maybe b
  data forall b.   CD _ _           = CD6 (Maybe b)

instance C Double where
  type forall _b. CT _ _ = Bool
  data forall _b. CD _ _ = CD7
