{-# LANGUAGE TypeFamilies #-}

module ExplicitForAllFams3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family H a b where
  forall _a.   H [_a] (Maybe b) = Double

type family J a
type instance forall _a.   J (_a, b) = Bool

data family K a
data instance forall _a.   K (_a, b)    = K4 Bool

data family L a
newtype instance forall _a.   L (_a, b)    = L4 { unL4 :: Bool    }

class C a where
  type CT a b
  data CD a b
instance C Int where
  type forall _a.   CT [_a] (Maybe b) = Bool
  data forall _a.   CD [_a] (Maybe b) = CD4 Bool
