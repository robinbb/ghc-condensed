module Blah ( foo ) where
import Data.Int (Int)
import System.IO (IO)
import Prelude (Double)
import Foreign.Ptr ( FunPtr )
type Bar = Int -> Double -> Double -> Double -> IO ()
foreign import ccall unsafe "dynamic" foo :: FunPtr Bar -> Bar
