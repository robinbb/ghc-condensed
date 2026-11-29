{-# LANGUAGE DefaultSignatures #-}
module T12918a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Monad.Trans.Class

class Monad m => MonadSupply m where
  fresh :: m Integer
  default fresh :: MonadTrans t => t m Integer
  fresh = lift fresh
