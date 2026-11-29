{-# OPTIONS_GHC -fwarn-unused-imports #-}
module Test where

import Data.Function (id)
import Control.Monad (Monad(return))
import System.IO (IO)

import qualified Control.Monad (ap)
-- Test that GHC warns about the following unused import:
import qualified Control.Monad.Reader

foo :: IO ()
foo = return id `Control.Monad.ap` return ()
