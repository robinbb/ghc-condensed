{-# LANGUAGE ForeignFunctionInterface #-}
module Main where
import Prelude  -- prelude-imports: no dump; list the names by hand
foreign import ccall "hello"
  hello :: IO ()
main :: IO ()
main = hello
