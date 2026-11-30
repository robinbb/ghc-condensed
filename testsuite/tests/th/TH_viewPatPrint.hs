{-# LANGUAGE ViewPatterns, QuasiQuotes #-}

module Main where

import Control.Monad ((>>), (>>=))

import Data.Function (id)
import System.IO (print, putStrLn)

import Language.Haskell.TH

main = do
  p <- runQ [p|(id -> x)|]
  print p
  putStrLn (pprint p)
