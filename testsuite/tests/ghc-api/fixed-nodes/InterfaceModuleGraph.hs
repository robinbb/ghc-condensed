{-# LANGUAGE RecordWildCards #-}
module Main where

import Control.Monad (fail, (>>=))
import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Right))
import Data.Bool (Bool(True), not)
import Data.Function (($))
import Control.Monad (Monad(return, (>>)))
import Data.Monoid (Monoid(mempty))
import System.IO (FilePath, IO, print, putStrLn)

import GHC
import GHC.Driver.Monad
import GHC.Driver.Env
import GHC.Driver.Downsweep
import GHC.Unit.Module.Graph
import GHC.Unit.Types
import System.Environment
import Data.IORef (newIORef)
import Control.Exception (ExceptionWithContext(..), SomeException)
import Control.Monad.Catch (handle, throwM)
import Control.Exception.Context
import GHC.Utils.Outputable
import Data.List
import GHC.Driver.Ppr
import GHC.Unit.Home


main :: IO ()
main = do
    [libdir] <- getArgs
    runGhc (Just libdir) $ handle (\(ExceptionWithContext c e :: ExceptionWithContext SomeException) ->
      liftIO $ putStrLn (displayExceptionContext c) >> print e >> throwM e) $ do

      -- Set up session
      dflags <- getSessionDynFlags
      setSessionDynFlags (dflags { verbosity = 1 })
      hsc_env <- getSession
      setSession $ hscSetActiveUnitId mainUnitId hsc_env

      -- Get ModSummaries for our test modules
      msA <- getModSummaryFromTarget "T1A.hs"
      msB <- getModSummaryFromTarget "T1B.hs"
      msC <- getModSummaryFromTarget "T1C.hs"

      let targets = [ Target (TargetModule (ms_mod_name msA)) True (moduleUnitId $ ms_mod msA) Nothing
                    , Target (TargetModule (ms_mod_name msB)) True (moduleUnitId $ ms_mod msB) Nothing
                    , Target (TargetModule (ms_mod_name msC)) True (moduleUnitId $ ms_mod msC) Nothing
                    ]

      setTargets targets

      -- Compile interfaces for our modules
      load LoadAllTargets

      hsc_env <- getSession
      setSession $ hsc_env { hsc_dflags = (hsc_dflags hsc_env) { ghcMode = OneShot } }
      hsc_env <- getSession


      -- Create ModNodeKeys with unit IDs
      let keyA = msKey msA
          keyB = msKey msB
          keyC = msKey msC

      let mkGraph s = do
            summ_cache <- newIORef mempty
            imps_cache <- newIORef mempty
            ([], nodes) <- downsweepFromRootNodes hsc_env summ_cache imps_cache Nothing [] True DownsweepUseFixed s []
            return $ mkModuleGraph nodes

      graph <- liftIO $ mkGraph [ModuleNodeCompile msC]

      liftIO $ putStrLn "loaded"
      -- 1. Check that the module graph is valid
      let invariantErrors = checkModuleGraph graph

      case invariantErrors of
        [] -> liftIO $ putStrLn "PASS Test passed"
        errors -> do
          liftIO $ putStrLn "FAIL Test failed - invariant violations"
          liftIO $ putStrLn $ showSDoc dflags $ vcat (map ppr errors)

      -- 2. Check that from the root, we can reach the "ghc-internal" package.
      let ghcInternalPackage = NodeKey_ExternalUnit ghcInternalUnitId
      let root = NodeKey_Module keyC
      let reached = mgQuery graph root ghcInternalPackage
      if not reached
        then liftIO $ putStrLn "FAIL Test failed - cannot reach ghc-internal"
        else liftIO $ putStrLn "PASS Test passed"



      where

        -- Helper to get ModSummary from a target file
        getModSummaryFromTarget :: FilePath -> Ghc ModSummary
        getModSummaryFromTarget file = do
          hsc_env <- getSession
          summ_cache <- liftIO $ newIORef mempty
          Right ms <- liftIO $ summariseFile hsc_env (DefiniteHomeUnit mainUnitId Nothing) summ_cache file Nothing Nothing
          return ms
