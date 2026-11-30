{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE UndecidableSuperClasses #-}

module T21909 where

import Prelude (fromInteger)

import Data.Functor ((<$>))
import Control.Monad (Monad)
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import Prelude (Num((+)))

import Data.Kind

class (Monad m, MyMonad (Inner m)) => MyMonad m where
  type Inner m :: Type -> Type
  foo :: m Int

works :: MyMonad m => m String
works = show <$> ((+ 1) <$> foo)

fails :: MyMonad m => m String
fails = show <$> fooPlusOne
  where
    fooPlusOne = (+ 1) <$> foo

alsoFails :: MyMonad m => m String
alsoFails =
  let fooPlusOne = (+ 1) <$> foo
   in show <$> fooPlusOne
