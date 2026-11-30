{-# LANGUAGE RecordWildCards #-}
module Main (main) where

import Control.Monad ((>>=))

import Data.List ((++))
import Data.Maybe (Maybe(Just))
import Data.Either (Either(Left, Right))
import Data.Function (($))
import Control.Monad (Monad((>>)))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import System.Exit (exitSuccess, exitFailure)
import System.IO (hPutStrLn, stderr)

import Criterion.IO (readJSONReports)
import Criterion.Main (defaultConfig)
import Criterion.Monad (withConfig)
import Criterion.Report (report)
import Criterion.Types (Config(reportFile, template))

import Options

main :: IO ()
main = do
    cmd <- parseCommandLine
    case cmd of
        Version -> putStrLn versionInfo >> exitSuccess
        Report{..} -> do
            let config = defaultConfig
                  { reportFile = Just outputFile
                  , template = templateFile
                  }

            res <- readJSONReports jsonFile
            case res of
                Left err -> do
                    hPutStrLn stderr $ "Error reading file: " ++ jsonFile
                    hPutStrLn stderr $ "  " ++ show err
                    exitFailure
                Right (_,_,rpts) -> withConfig config $ report rpts
