{-# OPTIONS -fwarn-unused-binds #-}
module ShouldCompile where

import Control.Monad ((>>=))

import Control.Monad (Monad(return))
import System.IO (getContents)

-- !!! should report the unused pattern variables (an error with no flag)
x :: [()]
x = [ () | y <- [] ]

z = do w <- getContents; return ()
