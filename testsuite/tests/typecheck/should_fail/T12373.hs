{-# LANGUAGE MagicHash, UnboxedTuples #-}

module T12373 where

import Control.Monad (Monad(return, (>>)))

import GHC.MVar
import GHC.Exts
import GHC.Types

main :: IO ()
main = IO (\rw -> newMVar# rw) >> return ()
