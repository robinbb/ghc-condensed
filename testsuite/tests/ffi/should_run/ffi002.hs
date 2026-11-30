{-# LANGUAGE ForeignFunctionInterface #-}
module Foo where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List (length)
import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Num((-)))

foreign export ccall foo :: Int -> IO Int

foo :: Int -> IO Int
foo n = return (length (f n))

f :: Int -> [Int]
f 0 = []
f n = n:(f (n-1))

