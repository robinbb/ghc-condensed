{-# LANGUAGE GADTs, ExistentialQuantification #-}

-- Fails (needs the (Ord a) in TypeSet 
-- c.f. gadt22.hs

module Expr where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Ord (Ord)
import Data.Int (Int)

import Data.Set (Set)
import qualified Data.Kind as K

data Type a where
    TypeInt     :: Type Int
    TypeSet     :: {- Ord a => -} Type a -> Type (Set a)
    TypeFun     :: Type a -> Type b -> Type (a -> b)

data Expr :: K.Type -> K.Type where
    Const :: Type a -> a -> Expr a

data DynExpr = forall a. DynExpr (Expr a)

withOrdDynExpr :: DynExpr -> (forall a. Ord a => Expr a -> b) -> Maybe b
withOrdDynExpr (DynExpr e@(Const (TypeSet _) _)) f = Just (f e)
withOrdDynExpr (DynExpr e@(Const TypeInt _)) f = Just (f e)
withOrdDynExpr _ _ = Nothing
