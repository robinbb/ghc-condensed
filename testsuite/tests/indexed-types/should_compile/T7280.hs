{-# LANGUAGE TypeFamilies #-}

module T7280 where

import Control.Monad (Monad)

import Data.Kind (Type)
import Prelude (error)

type family Mutable (v :: Type -> Type) :: Type -> Type -> Type
class MVector (v :: Type -> Type -> Type) a
class MVector (Mutable v) a => Vector v a where
   copy :: Monad m => Mutable v s a -> v a -> m ()

data Chunk v s a = Chunk (forall m. (Monad m, Vector v a) => Mutable v s a -> m ())

vstep (v:vs) = Chunk (\mv -> copy mv v)
vstep _ = error "vstep: unexpected argument"
