{-# LANGUAGE Strict #-}

module Main where

import Prelude

main = do
  ~_ <- return (error "don't error here!")
  _ <- return (error "error here!") -- this binding should be strict
  print "should never reach here"
