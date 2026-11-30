{-# LANGUAGE PackageImports #-}

module Main where

import Control.Monad (fail, (>>=))
import Prelude (fromInteger, fromRational, negate)

import Data.List ((++))
import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(False, True), (&&))
import Data.Function (($))
import Control.Monad (Monad(return, (>>)))
import Data.Eq (Eq((/=), (==)))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import qualified Data.ByteString.Lazy as L
import System.Environment
import qualified "cryptohash" Crypto.Hash as Old
import "cryptonite" Crypto.Hash

main = do
    args <- getArgs
    case args of
        [] -> error "usage: bench <big-file>"
        "old" : x : _ -> do
            r <- L.readFile x
            let d = Old.hashlazy r :: Old.Digest Old.SHA1
            putStrLn $ show d
        x : _ -> do
            r <- L.readFile x
            let d = hashlazy r :: Digest SHA1
            putStrLn $ show d
