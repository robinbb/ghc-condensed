{-# LANGUAGE ForeignFunctionInterface #-}
module TestStub018 where
import Prelude  -- prelude-imports: no dump; list the names by hand
foreign export ccall f :: Int -> Int
f :: Int -> Int
f n = n + 1
