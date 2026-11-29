-- !!! Testing layout rule
module ShouldCompile where

import Control.Monad (Monad(return))
import System.IO (IO)

l1 :: IO ()
l1 = do
  return a
  where
   a = ()

l2 :: IO ()
l2 = do
  return a
 where
  a = ()

l3 :: IO ()
l3 = do
  return a
   where
   a = ()
