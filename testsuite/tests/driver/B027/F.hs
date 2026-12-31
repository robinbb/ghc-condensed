{-# LANGUAGE ForeignFunctionInterface #-}
module B027.F where
import Prelude
foreign export ccall f :: Int -> Int
f :: Int -> Int
f n = n + 1
