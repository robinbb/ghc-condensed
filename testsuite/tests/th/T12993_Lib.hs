{-# LANGUAGE TemplateHaskell #-}
module T12993_Lib (q) where
import Data.Int (Int)
data X = X { x :: Int }
q = [|x|]
