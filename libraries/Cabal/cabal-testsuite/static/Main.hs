{-# LANGUAGE CPP #-}
module Main where

import Control.Monad (Monad(return))
import System.IO (IO)

-- The build-depends of this executable are runtime dependencies of the
-- cabal testsuite, present so that the plan installs them; an unused
-- package is an error in this compiler, so each is imported, empty.
import Distribution.Simple ()
import Distribution.PackageDescription ()
import Distribution.Simple.SetupHooks ()
import Data.ByteString ()
import Test.Cabal.CheckArMetadata ()
import Data.Map ()
import System.Directory ()
import Control.Monad.Catch ()
import System.FilePath ()
import System.Process ()
import Data.Time ()
import Control.Monad.Trans.Class ()
#if !defined(mingw32_HOST_OS)
import System.Posix ()
#else
import System.Win32 ()
#endif

main :: IO ()
main = return ()
