
{-# LANGUAGE TypeFamilies #-}

module T20466 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Either (Either)
import Data.Bool (Bool)
import Data.Int (Int)

import Data.Kind (Type)

type family F (a :: Type) :: Type

type family G (a :: Type) :: Type

type Syn a b c = Either (G a) (G b)

class Cls (a :: Type)

instance {-# OVERLAPPABLE #-} Cls a

instance Cls (Either Int Bool)

foo :: forall a b c. Cls (Either a (F (Syn a b c))) => a -> b -> c -> Int
foo _ _ _ = 42

bar :: forall a b c. a -> b -> c -> Int
bar = foo

foo' :: Cls (Either Int (F Bool)) => Int
foo' = 42

bar' :: Int
bar' = foo'
