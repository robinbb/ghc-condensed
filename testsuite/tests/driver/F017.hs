{-# LANGUAGE ForeignFunctionInterface #-}
module TestStub017 where
import Prelude (fromInteger)
import Data.Int (Int)
import Prelude (Num((+)))
foreign export ccall f :: Int -> Int
f :: Int -> Int
f n = n + 1
