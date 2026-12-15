{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeFamilies #-}

module ExplicitForAllFams4a where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family H a b where
  forall a _b. H [a] (a,a)     = Float
  forall b.   H _ _           = Maybe b
