{-# LANGUAGE TemplateHaskell #-}
module T5737 where

import Prelude

import Language.Haskell.TH
makeAlpha n = [d| data Alpha = Alpha $(conT n) deriving (Show, Read) |]
