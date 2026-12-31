{-# LANGUAGE TemplateHaskell #-}
module OverloadedLabelsRun04_A where

import Prelude

import GHC.OverloadedLabels
import Language.Haskell.TH

instance IsLabel x (Q [Dec]) where
  fromLabel = [d| main = putStrLn "Ok" |]
