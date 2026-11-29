{-# LANGUAGE UnliftedDatatypes #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE TypeFamilyDependencies #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE TypeApplications #-}

module UnlDataInvalidResKind2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts
import GHC.Types

type Interpret :: Bool -> RuntimeRep
type family Interpret b = r | r -> b where
  Interpret True  = BoxedRep Lifted
  Interpret False = BoxedRep Unlifted

-- Not allowed, although well-typed after type fam reduction
type A :: TYPE (Interpret b)
data A = MkA Int
