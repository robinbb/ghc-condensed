{-# LANGUAGE Strict #-}

module Main where

import Control.Monad ((>>=))

import Control.Monad (Monad(return))
import System.IO (print)
import Prelude (error)

main = do
  ~a <- return (error "don't error here!")
  b <- return (error "error here!") -- this binding should be strict
  print "should never reach here"
