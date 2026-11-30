{-# OPTIONS_GHC -Wall #-}

-- Test #3263

module T3263 where

import Control.Monad ((>>))

import Control.Monad (Monad(return))
import System.IO (IO, getChar)

foo :: IO ()
foo = do { getChar
         ; return () }
