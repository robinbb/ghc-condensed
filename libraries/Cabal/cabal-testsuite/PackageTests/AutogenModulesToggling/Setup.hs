{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Data.String (fromString)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Distribution.Simple
import Distribution.Simple.LocalBuildInfo
import Distribution.Simple.PreProcess
import Distribution.Types.BuildInfo

import System.Directory

ppHGen :: BuildInfo -> LocalBuildInfo -> ComponentLocalBuildInfo -> PreProcessor
ppHGen _bi _lbi _clbi = PreProcessor
  { platformIndependent = True
  , ppOrdering          = unsorted
  , runPreProcessor     = mkSimplePreProcessor $ \inFile outFile _verbosity ->
      copyFile inFile outFile
  }

main :: IO ()
main = defaultMainWithHooks simpleUserHooks
  { hookedPreProcessors = ("hgen", ppHGen) : hookedPreProcessors simpleUserHooks
  }
