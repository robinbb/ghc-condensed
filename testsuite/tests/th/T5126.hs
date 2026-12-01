{-# LANGUAGE TemplateHaskell #-}
module T5126 where

import Data.Int (Int)
import Prelude (undefined)

import Language.Haskell.TH

f :: Q [Dec]
f =
    [d|
        x2 :: $(conT ''Int)
        x2 = undefined
    |]
