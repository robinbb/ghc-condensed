{-# LANGUAGE TypeFamilies, GADTs #-}
module T9574 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data KProxy (t :: Type) = KProxy
data Proxy p

class Funct f where
    type Codomain f :: Type

instance Funct ('KProxy :: KProxy o) where
    type Codomain 'KProxy = NatTr (Proxy :: o -> Type)

data NatTr (c :: o -> Type) where
    M :: (forall (a :: o). Proxy a) -> NatTr (c :: o -> Type)

p :: forall o (c :: o -> Type). NatTr c
p = M t where
    M t = undefined :: Codomain ('KProxy :: KProxy o)
