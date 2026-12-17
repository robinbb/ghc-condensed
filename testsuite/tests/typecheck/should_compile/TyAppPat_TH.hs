{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE TemplateHaskell #-}

module Main where

import Data.Maybe (Maybe(Just))
import System.IO (print)

import Language.Haskell.TH

apat :: Q Pat
apat = [p| Just @[_] xs |]

main = do
  print ()
