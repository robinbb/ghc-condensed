{-# LANGUAGE TemplateHaskell #-}
module Main where

import Data.Function (($))
import Control.Monad (Monad(return))
import System.IO (IO, putStrLn)

import Language.Haskell.TH

main :: IO ()
main = putStrLn $(return $ LitE $ StringL "hello")
