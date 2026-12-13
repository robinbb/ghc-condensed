{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeOperators #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE ConstraintKinds #-}

module T21338 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind ( Type, Constraint )
import Data.Proxy ( Proxy(..) )

newtype K a b = K a

type NP :: (Type -> Type) -> [Type] -> Type
data NP f xs where

data FieldInfo a

type All :: [Type] -> Constraint
type family All xs where {}

data ConstructorInfo :: [Type] -> Type where
  Record :: All xs => NP (K String) xs -> ConstructorInfo xs

hmap :: (forall a. f a -> g a) -> h f xs -> h g xs
hmap _ _ = undefined

foo :: forall a flds. Proxy a -> ConstructorInfo flds
foo = undefined

fieldNames :: forall (a :: Type) flds. Proxy a -> NP (K String) flds
fieldNames p = case foo @a p {- @flds -} of
  Record np -> hmap id np
  _ -> hmap undefined @flds
       -- The last line caused a "No skolem info" panic on GHC 9.2 and below.
