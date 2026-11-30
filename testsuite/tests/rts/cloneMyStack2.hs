{-# LANGUAGE BangPatterns #-}

module Main where

import Data.Eq ((==))
import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Functor (Functor((<$)))
import Control.Monad (Monad(return, (>>)))
import System.IO (print)
import Prelude (Num((-)))

import GHC.Stack.CloneStack

main = foo 100

{-# NOINLINE foo #-}
foo 0 = () <$ getStack
foo n = print "x" >> foo (n - 1) >> print "x"

-- This shouldn't segfault
getStack = do
  !s <- cloneMyStack
  return ()
