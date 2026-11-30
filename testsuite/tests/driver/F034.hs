{-# LANGUAGE ForeignFunctionInterface #-}
module TestStub034 where
import Prelude (fromInteger)
import Data.Int (Int)
import Prelude (Num((+)))
foreign export ccall f :: Int -> Int
f :: Int -> Int
f n = n + 1
