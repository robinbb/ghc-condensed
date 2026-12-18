-- !!! do & where interaction
module ShouldCompile where

import Control.Monad ((>>=))

import Control.Monad (Monad(return))
import System.IO (IO)

f1 :: IO a -> IO [a]
f1 x = do
  v <- x
  return [v]
 where
  _g x' = [x',x']

f2 :: IO a -> IO [a]
f2 x = do
  v <- x
  return (g v)
   where
    g x' = [x',x']

f3 :: IO a -> IO [a]
f3 x = do
  v <- x
  return (g v)
  where
   g x' = [x',x']

