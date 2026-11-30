{-# LANGUAGE ForeignFunctionInterface #-}

module Main where

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)

import System.IO (IO, putStrLn)

import Foreign
import GHC.ForeignPtr


foreign import ccall "&f" fptr :: FunPtr (Ptr Int -> IO ())

main :: IO ()
main = do
    with (33 :: Int) test
    where
        test p = do
            f <- newForeignPtr_ p
            addForeignPtrFinalizer fptr f
            addForeignPtrConcFinalizer f (putStrLn "Haskell finalizer")
