{-# LANGUAGE TypeFamilies, FunctionalDependencies #-}
{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
module T10753 where

import Prelude (error)
import Control.Monad ((>>=))

import Data.Functor (Functor(fmap))
import Control.Monad (Monad(return))
import Control.Applicative (Applicative(pure, (<*>)))

import Data.Kind (Type)

class MonadState s m | m -> s where
  get :: m s
  get = error "get: not implemented"

newtype StateT s m a = StateT { runStateT :: s -> m (a,s) }
instance (Monad m) => Monad (StateT s m) where
  (>>=) = error ">>=: not implemented"
instance (Functor m, Monad m) => Applicative (StateT s m) where
  pure = error "pure: not implemented"
  (<*>) = error "<*>: not implemented"
instance (Functor m) => Functor (StateT s m) where
  fmap = error "fmap: not implemented"

instance (Monad m) => MonadState s (StateT s m) where

class HasConns (m :: Type -> Type) where
    type Conn m

foo :: (Monad m) => StateT (Conn m) m ()
foo =
    do _ <- get
       return ()
