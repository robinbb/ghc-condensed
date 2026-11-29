{-# LANGUAGE UnliftedNewtypes #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE MagicHash #-}
{-# LANGUAGE TypeApplications #-}

module UnliftedNewtypesOverlap where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

data family DF :: TYPE r
data instance DF @LiftedRep = MkDF4 | MkDF5
newtype instance DF @LiftedRep = MkDF6 Int
