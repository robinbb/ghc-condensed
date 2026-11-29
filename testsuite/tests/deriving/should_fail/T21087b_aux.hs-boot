{-# language DerivingVia #-}
{-# language TypeFamilies #-}

module T21087b_aux where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.TypeLits

data family Z :: k

deriving via 0 instance KnownNat Z
