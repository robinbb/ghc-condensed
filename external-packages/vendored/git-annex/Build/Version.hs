{- Package version determination. -}

{-# LANGUAGE OverloadedStrings #-}

module Build.Version where

import Data.String (fromString)
import Prelude (fromInteger, maybe, error)

import Data.List (concat, drop, null, takeWhile, unlines, words, (++),
                  (!!))
import Data.Maybe (Maybe(Just))
import Data.Bool (Bool)
import Data.Function (($), (.))
import Data.Functor ((<$>))
import Control.Monad (Monad(return, (>>=)))
import Data.Eq (Eq((/=), (==)))
import Data.String (String)
import System.IO (IO)

import System.Environment
import Data.Char

import Utility.Monad
import Utility.Exception
import Utility.OsPath
import Utility.FileSystemEncoding
import Utility.Process
import qualified Utility.FileIO as F
import qualified Data.List.NonEmpty as NE

type Version = String

{- Set when making an official release. (Distribution vendors should set
 - this too.) -}
isReleaseBuild :: IO Bool
isReleaseBuild = (== Just "1") <$> catchMaybeIO (getEnv "RELEASE_BUILD")

{- Version comes from the CHANGELOG, plus the git rev of the last commit.
 - This works for autobuilds, ad-hoc builds, etc.
 -
 - If git or a git repo is not available, or something goes wrong,
 - or this is a release build, just use the version from the CHANGELOG. -}
getVersion :: IO Version
getVersion = do
        changelogversion <- getChangelogVersion
        ifM (isReleaseBuild)
                ( return changelogversion
                , catchDefaultIO changelogversion $ do
                        gitversion <- takeWhile (\c -> isAlphaNum c) <$> readProcess "sh"
                                [ "-c"
                                , "git log -n 1 --format=format:'%H'"
                                ]
                        return $ if null gitversion
                                then changelogversion
                                else concat
                                        [ changelogversion
                                        , "-g"
                                        , gitversion
                                        ]
                )
        
getChangelogVersion :: IO Version
getChangelogVersion = do
        changelog <- F.readFileString (literalOsPath "CHANGELOG")
        let verline = takeWhile (/= '\n') changelog
        return $ middle (words verline !! 1)
  where
        middle = drop 1 . (maybe (error "init: empty list") NE.init . NE.nonEmpty)

writeVersion :: Version -> IO ()
writeVersion ver = catchMaybeIO (F.readFile' f) >>= \case
        Just s | s == body -> return ()
        _ -> F.writeFile' f body
  where
        body = encodeBS $ unlines $ concat
                [ header
                , ["packageversion :: String"]
                , ["packageversion = \"" ++ ver ++ "\""]
                , footer
                ]
        header = [
                  "{- Automatically generated. -}"
                , ""
                ]
        footer = []
        f = literalOsPath "Build/Version"
