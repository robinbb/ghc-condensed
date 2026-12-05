
module T11552 where

import Data.Maybe (Maybe)
import Data.Function (($), (.))
import Data.Functor (Functor(fmap))
import Control.Applicative (Applicative(pure, (<*>)))
import Prelude (undefined)

newtype MaybeT m a =
  MaybeT { runMaybeT :: m (Maybe a) }

instance (Functor m) => Functor (MaybeT m) where
  fmap f (MaybeT ma) =
    MaybeT $ (fmap . fmap) f ma

instance forall f . (Applicative f) => Applicative (MaybeT f) where
  pure :: a -> MaybeT f a
  pure x = MaybeT (pure (pure x))

  (<*>) :: forall a b . Applicative f => MaybeT f (a -> b) -> MaybeT f a -> MaybeT f b
  (MaybeT fab) <*> (MaybeT mma) =
   let _fab' :: f (Maybe (a -> b))
       _fab' = fab
   in MaybeT $ undefined
