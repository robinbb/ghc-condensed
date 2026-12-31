{-# LANGUAGE TemplateHaskell #-}
module T5126 where

import Prelude

import Language.Haskell.TH

f :: Q [Dec]
f =
    [d|
        x2 :: $(conT ''Int)
        x2 = undefined
    |]
