module Main where
import Prelude
import Foreign.C.Types
foreign import ccall func :: IO CInt
main :: IO ()
main = print =<< func
