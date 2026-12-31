{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude

import Language.Haskell.TH

apat :: Q Pat
apat = [p| Just @[_] xs |]

main = do
  print ()
