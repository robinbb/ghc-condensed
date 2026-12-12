{-# LANGUAGE RecordWildCards #-}
{-# OPTIONS_GHC -Wall #-}
module Main where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger, error)

import Data.List (map)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(True))
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.String (String)
import System.IO (IO)

import System.Environment
import GHC

main :: IO ()
main = do
    flags <- getArgs
    runGhc' flags $ do
      dflags <- getSessionDynFlags
      setTargets [Target (TargetFile "T10052-input.hs" Nothing) True (homeUnitId_ dflags) Nothing]
      _success <- load LoadAllTargets
      return ()

runGhc' :: [String] -> Ghc a -> IO a
runGhc' args act = do
    let (libdir, flags) = case args of
          l : rest -> (l, map noLoc rest)
          []       -> error "T10052: no libdir argument"
    runGhc (Just libdir) $ do
      dflags0 <- getSessionDynFlags
      logger <- getLogger
      (dflags1, _leftover, _warns) <- parseDynamicFlags logger dflags0 flags
      let dflags2 = dflags1 {
              backend   = bytecodeBackend
            , ghcLink   = LinkInMemory
            , verbosity = 1
            }
      _newPkgs <- setSessionDynFlags dflags2
      act
