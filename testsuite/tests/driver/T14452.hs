{-# LANGUAGE CApiFFI #-}
{-# OPTIONS_GHC -optc-O3 #-}

module T14452 where
import Data.Int (Int)
import System.IO (IO)
foreign import capi unsafe "stdlib.h exit" c_exit :: Int -> IO ()
