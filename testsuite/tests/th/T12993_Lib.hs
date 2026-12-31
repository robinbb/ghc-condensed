{-# LANGUAGE TemplateHaskell #-}
module T12993_Lib (q, X(..)) where
import Prelude
data X = X { x :: Int }
q = [|x|]
