{-# LANGUAGE ImplicitParams #-}

-- Killed GHC 5.04.1

module Main where

import Prelude (fromInteger, fromRational)

import Data.Int (Int)
import System.IO (print)
import Prelude (Double)

type CTPar = ([Double],Int)

us :: (?ctPar :: CTPar) => [Double]
us = let (d,_) = ?ctPar in d

main = let ?ctPar = ([3.4],2) in print us 
