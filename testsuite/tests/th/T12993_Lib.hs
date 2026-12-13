{-# LANGUAGE TemplateHaskell #-}
module T12993_Lib (q, X(..)) where
import Data.Int (Int)
data X = X { x :: Int }
q = [|x|]
