{-# LANGUAGE TemplateHaskell #-}

module Main where

import Control.Monad (Monad((>>)))
import Control.Applicative (Applicative(pure))
import System.IO (IO)

import Control.Monad.IO.Class
import T25252B

main :: IO ()
main = pure $(liftIO foo >> [| () |])
