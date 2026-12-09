{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
{-# LANGUAGE ExistentialQuantification, FunctionalDependencies, PatternGuards #-}

module T4355 where


import Data.Function (id, ($), (.))
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Text.Show (Show(showsPrec))
import System.IO (IO)

import Data.Kind (Type)
import Data.Typeable
import Data.Maybe
import Prelude (error)

class (Eq t, Typeable t) => Transformer (t :: Type) (a :: Type) | t -> a where
    transform :: (LayoutClass l a) => t -> l a ->
        (forall l'. (LayoutClass l' a) => l' a -> (l' a -> l a) -> b) -> b

class HList (c :: Type) (a :: Type) where
    find :: (Transformer t a) => c -> t -> Maybe Int

class Typeable a => Message (a :: Type)

data EL l a = forall l'. (LayoutClass l' a) => EL (l' a) (l' a -> l a)

unEL :: (LayoutClass l a) => EL l a -> (forall l'. (LayoutClass l' a) => l' a -> b) -> b
unEL (EL x _) k = k x

transform' :: (Transformer t a, LayoutClass l a) => t -> EL l a -> EL l a
transform' t (EL l det) = transform t l (\l' det' -> EL l' (det . det'))

data Toggle (a :: Type) = forall t. (Transformer t a) => Toggle t
    deriving (Typeable)

instance (Typeable a) => Message (Toggle a)

data MultiToggle ts l a = MultiToggle{
    currLayout :: EL l a,
    currIndex :: Maybe Int,
    transformers :: ts
}

instance (Show ts, Show (l a), LayoutClass l a) => Show (MultiToggle ts l a) where
  showsPrec = error "showsPrec: not implemented"

class Show (layout a) => LayoutClass (layout :: Type -> Type) (a :: Type) where
    handleMessage :: layout a -> SomeMessage -> IO (Maybe (layout a))

instance (Typeable a, Show ts, HList ts a, LayoutClass l a)
      => LayoutClass (MultiToggle ts l) a where
    handleMessage mt m
        | Just (Toggle t) <- fromMessage m
        , i@(Just _) <- find (transformers mt) t
            = case currLayout mt of
                EL l det -> do
                    return . Just $
                        mt {
                            currLayout = (if cur then id else transform' t) (EL (det l) id)
                        }
                    where cur = (i == currIndex mt)
    handleMessage _ _ = error "handleMessage: unexpected arguments"

data SomeMessage = forall a. Message a => SomeMessage a

fromMessage :: Message m => SomeMessage -> Maybe m
fromMessage (SomeMessage m) = cast m
