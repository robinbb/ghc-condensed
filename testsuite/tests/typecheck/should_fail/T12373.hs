{-# LANGUAGE MagicHash, UnboxedTuples #-}

module T12373 where

import Prelude

import GHC.MVar
import GHC.Exts
import GHC.Types

main :: IO ()
main = IO (\rw -> newMVar# rw) >> return ()
