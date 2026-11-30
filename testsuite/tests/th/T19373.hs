{-# LANGUAGE TemplateHaskell #-}
module Main where

import Prelude (fromInteger)

import Data.Function ((.))
import Control.Monad (Monad((>>), (>>=)))
import Data.Int (Int)
import Data.Semigroup (Semigroup((<>)))
import System.IO (print, putStrLn)
import Prelude (Double, Integer)

import Data.Monoid (Sum)
import Language.Haskell.TH

dec :: DecsQ
dec = [d| default (Int, Double)
        |]

$([d| default (Integer, Sum Integer)
        |])

main = runQ dec >>= putStrLn . pprint
       >> print (4 <> 8)
