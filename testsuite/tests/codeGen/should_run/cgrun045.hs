
module Main( main ) where


import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)
import Prelude (error, seq)

main :: IO ()
main = seq (error "hello world!" :: Int) (return ())


