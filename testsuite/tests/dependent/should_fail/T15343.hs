{-# LANGUAGE TypeApplications #-}
module T15343 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

elimSing :: forall (p :: forall z. z). p
elimSing = undefined

data WhySym :: Type -> Type

hsym = elimSing @WhySym
