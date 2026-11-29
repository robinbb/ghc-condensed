{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -fdefer-type-errors #-}
module Main where

import Data.Bool (Bool(True))
import Data.Function (const)
import System.IO (print)
import Prelude (Num((+)))

import Language.Haskell.TH.Syntax

p :: Bool
p = $(const [| True |] ('a' + 'a'))

q :: Bool
q = $$(const [|| True ||] ('a' + 'a'))

main = print (p, q)
