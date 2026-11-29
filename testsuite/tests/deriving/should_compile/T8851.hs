{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}

module T8851 where

import Data.Functor (Functor(fmap))
import Control.Monad (Monad((>>=)))
import Text.Show (Show)
import Prelude (undefined)

import Control.Applicative

class Parsing m where
  notFollowedBy :: (Monad m, Show a) => m a -> m ()

data Parser a
instance Parsing Parser where
  notFollowedBy = undefined

instance Functor Parser where
  fmap = undefined
instance Applicative Parser where
  pure = undefined
  (<*>) = undefined
instance Monad Parser where
  (>>=) = undefined

newtype MyParser a = MkMP (Parser a)
  deriving Parsing
