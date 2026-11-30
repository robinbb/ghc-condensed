module Main where

import Control.Monad (fail, (>>=), (>>))

import Data.List (elem)
import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))
import Data.Function (($))
import Data.Functor ((<$>))
import Control.Monad (Monad(return))
import System.IO (print)

import GHC
import GHC.Unit.State
import GHC.Driver.Monad
import GHC.Driver.Session
import GHC.Driver.Env
import GHC.Utils.Outputable
import GHC.Unit.Module
import System.Environment

main =
  do [libdir] <- getArgs
     _ <- runGhc (Just libdir) $ do
                dflags <- getSessionDynFlags
                setSessionDynFlags dflags
                state <- hsc_units <$> getSession
                liftIO $ print (mkModuleName "GHC.Utils.Outputable" `elem` listVisibleModuleNames state)
     _ <- runGhc (Just libdir) $ do
                dflags <- getSessionDynFlags
                setSessionDynFlags (dflags {
                    packageFlags = [ExposePackage "-package ghc"
                                                  (PackageArg "ghc")
                                                  (ModRenaming True [])]
                    })
                state <- hsc_units <$> getSession
                liftIO $ print (mkModuleName "GHC.Utils.Outputable" `elem` listVisibleModuleNames state)
     return ()
