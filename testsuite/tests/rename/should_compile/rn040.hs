{-# OPTIONS -fwarn-unused-binds #-}
module ShouldCompile where

import Control.Monad ((>>=))

import Control.Monad (Monad(return))
import System.IO (getContents)

-- !!! should produce warnings about unused identifiers
x :: [()]
x = [ () | y <- [] ]

z = do w <- getContents; return ()
