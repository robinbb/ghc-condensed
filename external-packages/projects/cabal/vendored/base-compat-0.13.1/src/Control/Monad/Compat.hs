{-# LANGUAGE CPP #-}
module Control.Monad.Compat (
  module Base
, MonadPlus(..)
) where


import Control.Monad as Base hiding (fail)
import Control.Monad.Fail as Base


