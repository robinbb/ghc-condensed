{-# LANGUAGE GADTs #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeOperators #-}
module Bug where

import Data.Either (Either)
import Prelude (Num((+)))

import Data.Type.Equality

data S (a :: Either x y)

mkRefl :: n :~: j
mkRefl = Refl

right :: forall x y (r :: Either x y).
         S r -> ()
right no =
  case mkRefl @x @y of
    Refl -> no + _
