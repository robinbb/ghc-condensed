{-# LANGUAGE TemplateHaskell #-}
module Foo where

import Prelude

import Language.Haskell.TH

x :: Int
x = let _args = [| show $(varE (mkName "x")) |]
    in undefined
