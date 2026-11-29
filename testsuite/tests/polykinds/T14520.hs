{-# Language TypeFamilies, TypeOperators, AllowAmbiguousTypes #-}

module T14520 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type a ~>> b = (a, b) -> Type

data family Sing (a::k)

type family XXX (f::a~>>b) (x::a) :: b

type family Id   :: (kat :: a ~>> (a ~>> Type)) `XXX` (b :: a) `XXX` b

sId :: Sing w -> Sing (Id :: bat w w)
sId = sId
