
{-# LANGUAGE MonadComprehensions #-}

module Foo where

import Control.Monad (return, (>>=))

import Control.Monad.Zip

foo :: MonadZip m => m ()
foo = [ ()
      | () <- foo
      | () <- foo
      ]

