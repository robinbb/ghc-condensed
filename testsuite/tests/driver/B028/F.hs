{-# LANGUAGE ForeignFunctionInterface #-}
module B028.F where
import Data.Int (Int)
import Prelude (Num((+)))
foreign export ccall f :: Int -> Int
f :: Int -> Int
f n = n + 1
