module Main where

import Control.Monad (fail, (>>=), (>>))

import Data.Maybe (Maybe(Just))
import Data.Either (Either)
import Data.Function (($))

import System.IO
import GHC.Driver.Session
import GHC
import GHC.Utils.Exception
import GHC.Unit.Module
import GHC.Data.FastString
import GHC.Utils.Monad
import System.Environment( getArgs )
import GHC.Builtin.Modules
import Control.Monad.Catch as MC

main :: IO()
main
  = do  [libdir] <- getArgs
        _ <- runGhc (Just libdir) $ do
          dflags <- getSessionDynFlags
          setSessionDynFlags dflags
          liftIO (setUnsafeGlobalDynFlags dflags)

          setContext [ IIDecl (simpleImportDecl pRELUDE_NAME)
                     , IIDecl (simpleImportDecl (mkModuleNameFS (fsLit "System.IO")))]
          _ <- runDecls "data X = Y ()"
          _ <- execStmt "print True" execOptions
          _ <- MC.try $ execStmt "print (Y ())" execOptions :: GhcMonad m => m (Either SomeException ExecResult)
          _ <- runDecls "data X = Y () deriving Show"
          _ <- dynCompileExpr "'x'"
          _ <- execStmt "print (Y ())" execOptions
          execStmt "System.IO.hFlush System.IO.stdout" execOptions
        print "done"
