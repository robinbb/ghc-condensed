{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -fdefer-type-errors #-}
module Main where

import Prelude

p :: Bool
p = $(const [| True |] ('a' + 'a'))

q :: Bool
q = $$(const [|| True ||] ('a' + 'a'))

main = print (p, q)
