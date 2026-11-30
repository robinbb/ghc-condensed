{-# LANGUAGE Haskell2010 #-}
module ReaderT where

import GHC.Records (getField)

import Prelude

newtype ReaderT r m a = ReaderT { runReaderT :: r -> m a }
