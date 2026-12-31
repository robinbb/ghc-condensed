module Test where

import Prelude

import qualified Control.Monad (ap)
-- Test that GHC warns about the following unused import:
import qualified Control.Monad.Reader

foo :: IO ()
foo = return id `Control.Monad.ap` return ()
