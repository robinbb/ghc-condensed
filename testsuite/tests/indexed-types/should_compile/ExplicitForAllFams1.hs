{-# LANGUAGE TypeFamilies #-}

module ExplicitForAllFams where

import Data.Maybe (Maybe)
import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (Double)

import Data.Proxy
import Data.Kind

-- From Proposal 0007

data family F a
data instance forall (_x :: Bool). F (Proxy _x) = MkF

class C a where
  type G a b
instance forall a. C [a] where
  type forall _b. G [a] _b = Int

type family H a b where
  forall _x _y. H [_x] (Proxy _y) = Double
  forall z.   H z   z         = Bool

-- More tests

type family D a b where
  forall (_a :: Type -> Type) (_b :: _a Int) _k (_c :: _k). D (Proxy _b) (Proxy _c) = ()
  forall (_a :: Bool) (_b :: Proxy _a). D (Proxy _b) () = Int
  forall (a :: Type). D a a = Maybe a
