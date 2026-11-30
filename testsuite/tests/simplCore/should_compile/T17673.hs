module T17673 where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Bool (otherwise)
import Control.Monad (Monad(return))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Num((*), (-)))

facIO :: Int -> IO Int
facIO n | n < 2     = return 1
        | otherwise = do n' <- facIO (n-1); return (n*n')
{-# NOINLINE facIO #-}
