{-# LANGUAGE TypeData, TypeFamilies #-}
module Main where

import Data.Maybe (Maybe(Just))
import Data.Function (id)
import Data.Int (Int)
import System.IO (IO, print)

import Type.Reflection
import Data.Type.Equality
import Prelude (error)

data Proxy a
type data X1 = T -- defines type constructor T
data X2 = T      -- defines type constructor 'T

data family F p

newtype instance F (Proxy T) = ID (forall a. a -> a)
newtype instance F (Proxy 'T) = UC (forall a b. a -> b)

-- This should fail at runtime because these are different types
eq :: T :~~: 'T
eq = case eqTypeRep typeRep typeRep of { Just eq -> eq; _ -> error "eq: unexpected value" }

p :: a :~~: b -> F (Proxy a) :~: F (Proxy b)
p HRefl = Refl

uc :: a -> b
uc = case castWith (p eq) (ID id) of UC a -> a

main :: IO ()
main = print (uc 'a' :: Int)
