{- git-annex concurrency utilities
 -
 - Copyright 2020 Joey Hess <id@joeyh.name>
 -
 - Licensed under the GNU AGPL version 3 or higher.
 -}

module Annex.Concurrent.Utility where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Functor ((<$>))
import Control.Monad (Monad(return))
import Data.Ord (Ord(min))
import Data.Int (Int)
import System.IO (IO)

import Annex
import Types.Concurrency

import GHC.Conc

getConcurrency :: Annex Concurrency
getConcurrency = getConcurrency' <$> getState concurrency

getConcurrency' :: ConcurrencySetting -> Concurrency
getConcurrency' (ConcurrencyCmdLine c) = c
getConcurrency' (ConcurrencyGitConfig c) = c

{- Honor the requested level of concurrency, but only up to the number of
 - CPU cores. Useful for things that are known to be CPU bound. -}
concurrencyUpToCpus :: Concurrency -> IO Int
concurrencyUpToCpus c = do
        let cn = case c of
                Concurrent n -> n
                NonConcurrent -> 1
                ConcurrentPerCpu -> 1
        pn <- getNumProcessors
        return (min cn pn)
