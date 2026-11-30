{-# LANGUAGE TemplateHaskell, GADTs #-}
module Main where

import Control.Monad ((>>=))

import Data.Bool (Bool)
import Data.Function (($))
import System.IO (IO, putStrLn)

import Language.Haskell.TH

main :: IO ()
main = do
  x <- [d| data MyData where { D1 :: MyData; D2 :: Bool -> MyData } |]
  putStrLn $ pprint x
