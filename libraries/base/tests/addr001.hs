-- !!! Testing that Show for Addr is OK..
module Main(main) where

import Control.Monad ((>>))

import Data.Bounded (Bounded(maxBound, minBound))
import System.IO (IO, print)

import Foreign.Ptr

main :: IO ()
main = do
  print (nullPtr `plusPtr` maxBound)
  print (nullPtr `plusPtr` minBound)

