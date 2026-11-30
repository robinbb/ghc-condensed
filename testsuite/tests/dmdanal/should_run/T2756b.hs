module Main where

import Control.Monad ((>>=))

import Control.Monad (Monad(return))
import System.IO (IO)
import Prelude (error)

data X = X ()

{-# NOINLINE newX #-}
newX :: () -> IO X
newX n = do
    let {-# NOINLINE value #-}
        value = n
    return (X value)

main = do
    x <- newX (error "Why?")
    case x of
        X _ -> return ()
