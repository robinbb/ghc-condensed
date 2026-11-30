module Foo where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Control.Monad (Monad(return))
import Data.Ord (Ord((>)))
import Data.Int (Int)
import System.IO (IO, print)

f x = (g, g)
  where
    g :: Int -> IO Int
    g y = do { if y>2 then print x else return ()
             ; foogle y }

foogle :: Int -> IO Int
{-# NOINLINE foogle #-}
foogle n = return n
