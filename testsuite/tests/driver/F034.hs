{-# LANGUAGE ForeignFunctionInterface #-}
module TestStub034 where
import Prelude
foreign export ccall f :: Int -> Int
f :: Int -> Int
f n = n + 1
