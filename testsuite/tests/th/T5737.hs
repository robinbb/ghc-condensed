{-# LANGUAGE TemplateHaskell #-}
module T5737 where

import Text.Read (Read)
import Text.Show (Show)

import Language.Haskell.TH
makeAlpha n = [d| data Alpha = Alpha $(conT n) deriving (Show, Read) |]
