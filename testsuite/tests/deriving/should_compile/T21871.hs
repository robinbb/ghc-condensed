{-# LANGUAGE DerivingVia, StandaloneDeriving #-}

module T21871 where

import Prelude

import Control.Monad.Trans.Reader
  ( ReaderT(ReaderT) )

newtype FooT m a = FooT
  { runFooT :: Int -> m a
  }
  deriving Functor via ReaderT Int m
