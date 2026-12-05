{-# LANGUAGE TemplateHaskell #-}
module Foo where

import Data.Int (Int)
import Text.Show (Show(show))
import Prelude (undefined)

import Language.Haskell.TH

x :: Int
x = let _args = [| show $(varE (mkName "x")) |]
    in undefined
