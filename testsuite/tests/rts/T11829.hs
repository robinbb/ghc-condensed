module Main where
import Control.Monad ((=<<))
import System.IO (IO, print)
import Foreign.C.Types
foreign import ccall func :: IO CInt
main :: IO ()
main = print =<< func
