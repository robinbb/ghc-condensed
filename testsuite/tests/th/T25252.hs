{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude

import Control.Monad.IO.Class
import T25252B

main :: IO ()
main = pure $(liftIO foo >> [| () |])
