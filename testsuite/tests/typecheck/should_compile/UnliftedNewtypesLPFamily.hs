{-# LANGUAGE TypeFamilies, GADTs, UnliftedNewtypes #-}

module UnliftedNewtypesLPFamily where

import GHC.Exts

data family DF (a :: k) :: k

newtype instance DF (_ :: TYPE _) where
  MkDF :: forall (r :: RuntimeRep) (a :: TYPE r). a -> DF a
