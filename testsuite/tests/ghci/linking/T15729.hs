module T15729 (main) where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Data.List (foldr1)
import Data.Function (($))
import Control.Monad (mapM)
import System.IO (IO, print)
import Prelude (Num((-)))

import Foreign
import Foreign.C

foreign import ccall unsafe "readBss"
  readBss :: Int -> IO Int

main :: IO ()
main = do
  prefix <- mapM readBss [0 .. 10]
  print prefix
  samples <- mapM readBss [0, 19 .. bit 20 - 1]
  print $ foldr1 (.|.) samples
