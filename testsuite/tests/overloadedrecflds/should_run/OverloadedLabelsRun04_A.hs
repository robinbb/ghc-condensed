{-# LANGUAGE TemplateHaskell #-}
module OverloadedLabelsRun04_A where

import System.IO (putStrLn)

import GHC.OverloadedLabels
import Language.Haskell.TH

instance IsLabel x (Q [Dec]) where
  fromLabel = [d| main = putStrLn "Ok" |]
