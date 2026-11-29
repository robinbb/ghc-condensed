{-# LANGUAGE ForeignFunctionInterface #-}

import Control.Monad (Monad((>>=)))
import Data.Int (Int)
import System.IO (IO, print)
foreign import ccall unsafe "read_from_b" readFromB :: IO Int

main :: IO ()
main = readFromB >>= print
