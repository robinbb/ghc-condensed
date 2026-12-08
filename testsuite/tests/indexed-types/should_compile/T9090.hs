{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
{-# LANGUAGE ConstraintKinds, TypeFamilies #-}

module T9090 where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool)
import Data.Eq (Eq((/=)))
import Prelude (error)

import GHC.Exts (Constraint)

type family F (c :: Constraint) :: Constraint
type instance F (Eq a) = Eq a

-- checks
f :: Eq b => (forall a. F (Eq a) => f a -> Bool) -> f b -> Bool
f _ = error "urk" -- g x = g x

-- checks
f' :: Eq b => (forall a. Eq a => f a -> Bool) -> f b -> Bool
f' = f

-- checks, so GHC seems to think that both types are interchangeable
f'' :: Eq b => (forall a. F (Eq a) => f a -> Bool) -> f b -> Bool
f'' = f'

-- checks
test' y = f' (\case (Just x) -> x /= x
                    _ -> error "test': unexpected value") y

-- fails
test y = f (\case (Just x) -> x /= x
                  _ -> error "test: unexpected value") y

-- fails too, unsurprisingly
test'' y = f'' (\case (Just x) -> x /= x
                      _ -> error "test'': unexpected value") y
