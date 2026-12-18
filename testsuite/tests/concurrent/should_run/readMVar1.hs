module Main where

import Data.Eq ((==))
import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Prelude (Num((-)))

import Control.Concurrent

main = do
    let i = 1000000
    m <- newMVar (0 :: Int)
    let readloop 0 = return ()
        readloop i' = do
            _ <- readMVar m
            readloop (i'-1)
        writeloop 0 = return ()
        writeloop i'' = do
            _ <- readMVar m
            writeloop (i''-1)
    _ <- forkIO $ readloop i
    writeloop i
